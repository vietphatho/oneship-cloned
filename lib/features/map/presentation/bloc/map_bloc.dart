import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/route_path.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/draw_polyline_arrow.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/create_delivery_marker_use_case.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/draw_single_route_use_case.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/fit_camera_to_route_use_case.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/focus_destination_use_case.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_event.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc(
    this._focusDestinationUseCase,
    this._fitCameraToRouteUseCase,
    this._createDeliveryMarkerUseCase,
    this._drawSingleRouteUseCase,
  ) : super(MapState()) {
    on<FocusDestinationEvent>(_onFocusDestinationEvent);
    on<SetMapCtrlEvent>(_onSetMapCtrl);
    on<UpdateTrackingCameraPositionEvent>(_onUpdateTrackingCamera);
    on<UpdateCurrentRouteEvent>(_onUpdateCurrentRoute);
    on<FitCameraToRouteEvent>(_onFitCameraToRoute);
  }

  final FocusDestinationUseCase _focusDestinationUseCase;
  final FitCameraToRouteUseCase _fitCameraToRouteUseCase;
  final CreateDeliveryMarkerUseCase _createDeliveryMarkerUseCase;
  final DrawSingleRouteUseCase _drawSingleRouteUseCase;

  FutureOr<void> _onFocusDestinationEvent(
    FocusDestinationEvent event,
    Emitter<MapState> emit,
  ) async {
    // emit(state.copyWith(mapAction: MapActionType.focusMyLocation));
    emit(state.copyWith(trackCameraPosition: true));
    if (state.mapCtrl != null) {
      await _focusDestinationUseCase.call(
        mapCtrl: state.mapCtrl!,
        desCoor: event.location,
        bearing: event.bearing,
      );
    }
    emit(state.copyWith(trackCameraPosition: false));
  }

  FutureOr<void> _onSetMapCtrl(SetMapCtrlEvent event, Emitter<MapState> emit) {
    emit(state.copyWith(mapCtrl: event.mapCtrl));
  }

  FutureOr<void> _onUpdateTrackingCamera(
    UpdateTrackingCameraPositionEvent event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(trackCameraPosition: event.isEnable));
  }

  FutureOr<void> _onUpdateCurrentRoute(
    UpdateCurrentRouteEvent event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(currentRoute: event.currentRoute));
  }

  FutureOr<void> _onFitCameraToRoute(
    FitCameraToRouteEvent event,
    Emitter<MapState> emit,
  ) async {
    emit(state.copyWith(trackCameraPosition: true));
    if (state.mapCtrl != null) {
      await _fitCameraToRouteUseCase.call(
        mapCtrl: state.mapCtrl!,
        routePoints: event.routePoints,
      );
    }
    emit(state.copyWith(trackCameraPosition: false));
  }

  Future<Symbol> addSymbols(LatLng geometry, String icon) async {
    return await state.mapCtrl!.addSymbol(
      SymbolOptions(geometry: geometry, iconImage: icon, iconSize: 0.25),
    );
  }

  Future<void> removeSymbol(Symbol symbol) async {
    await state.mapCtrl!.removeSymbol(symbol);
  }

  Future<Symbol> createDeliveryMarker({
    required int index,
    required LatLng geometry,
  }) async {
    return await _createDeliveryMarkerUseCase.call(
      mapCtrl: state.mapCtrl!,
      index: index,
      geometry: geometry,
    );
  }

  Future<void> calculateTspRoute(RoutePath? routePath) async {
    if (state.mapCtrl == null) return;

    try {
      final coordinates = routePath?.points?.coordinates ?? [];
      final routesGeometry =
          coordinates.map((coor) => formatLatLng(coor)).toList();
      await _drawSingleRouteUseCase.call(
        mapCtrl: state.mapCtrl!,
        routesGeometry: routesGeometry,
      );
      add(UpdateCurrentRouteEvent(currentRoute: routesGeometry));
      add(FitCameraToRouteEvent(routePoints: routesGeometry));
    } catch (e) {
      AppLogger().log('Draw route failed: $e', level: LogLevel.error);
    }
  }

  Future<void> clearMap() async {
    await state.mapCtrl?.clearSymbols();
    await state.mapCtrl?.clearPolylines();
    await DrawPolyline.clearAll(state.mapCtrl!);
    add(UpdateCurrentRouteEvent(currentRoute: null));
  }

  Future<void> clearRoute() async {
    if (state.mapCtrl == null) return;
    add(UpdateCurrentRouteEvent(currentRoute: null));

    await Future.wait([
      DrawPolyline.clearAll(state.mapCtrl!),
      state.mapCtrl!.clearPolylines(),
    ]);
  }

  LatLng formatLatLng(List<double> coordinates) {
    return LatLng(coordinates[1], coordinates[0]);
  }

  void updateTrackingCameraPosition({required bool isEnable}) {
    add(UpdateTrackingCameraPositionEvent(isEnable: isEnable));
  }

  void setMapCtrl(VietmapController mapCtrl) {
    add(SetMapCtrlEvent(mapCtrl));
  }

  void focusMyLocation({
    double bearing = 0.0,
  }) {
    add(FocusDestinationEvent(location: state.currentLocation!, bearing: bearing));
  }

  void fitCameraToLocation({
    required LatLng location,
    double bearing = 0.0,
    double tilt = 0.0,
  }) {
    add(FocusDestinationEvent(location: location, bearing: bearing));
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/focus_destination_use_case.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_event.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc(this._focusDestinationUseCase) : super(MapState()) {
    on<FocusToMyLocation>(_onFocusToMyLocationEvent);
    on<SetMapCtrlEvent>(_onSetMapCtrl);
    on<UpdateTrackingCameraPositionEvent>(_onUpdateTrackingCamera);
  }

  final FocusDestinationUseCase _focusDestinationUseCase;

  FutureOr<void> _onFocusToMyLocationEvent(
    FocusToMyLocation event,
    Emitter<MapState> emit,
  ) async {
    // emit(state.copyWith(mapAction: MapActionType.focusMyLocation));
    emit(state.copyWith(trackCameraPosition: true));
    if (state.mapCtrl != null) {
      await _focusDestinationUseCase.call(
        mapCtrl: state.mapCtrl!,
        desCoor: event.myLocation,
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

  Future<Symbol> addSymbols(LatLng geometry, String icon) async {
    return await state.mapCtrl!.addSymbol(
      SymbolOptions(geometry: geometry, iconImage: icon, iconSize: 0.25),
    );
  }

  Future<void> removeSymbol(Symbol symbol) async {
    await state.mapCtrl!.removeSymbol(symbol);
  }

  void updateTrackingCameraPosition({required bool isEnable}) {
    add(UpdateTrackingCameraPositionEvent(isEnable: isEnable));
  }

  void setMapCtrl(VietmapController mapCtrl) {
    add(SetMapCtrlEvent(mapCtrl));
  }

  void focusMyLocation({
    required LatLng myLocation,
    double bearing = 0.0,
    double tilt = 0.0,
  }) {
    add(FocusToMyLocation(myLocation: myLocation, bearing: bearing));
  }
}

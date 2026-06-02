import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/core/utils/snap_to_route_optimization.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/focus_destination_use_case.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/smooth_heading_use_case.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/smooth_location_use_case.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_event.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:rxdart/rxdart.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc(
    this._focusDestinationUseCase,
    this._smoothLocationUseCase,
    this._smoothHeadingUseCase,
  ) : super(const MapState()) {
    on<LoadMapStyleEvent>(_onInit);
    on<FocusToDestinationEvent>(_onFocusToMyLocationEvent);
    on<SetMapCtrlEvent>(_onSetMapCtrl);
    on<UpdateTrackingCameraPositionEvent>(_onSetTrackingCameraPosEvent);
    on<UpdateFollowingPointerEvent>(_onUpdateFollowingPointerEvent);
    on<UpdateCurrentHeadingEvent>(_onUpdateCurrentHeadingEvent);
    on<UpdateCurrentLocationEvent>(_onUpdateCurrentLocationEvent);
  }

  final FocusDestinationUseCase _focusDestinationUseCase;
  final SmoothLocationUseCase _smoothLocationUseCase;
  final SmoothHeadingUseCase _smoothHeadingUseCase;

  StreamSubscription? _compassSub;

  FutureOr<void> _onInit(
    LoadMapStyleEvent event,
    Emitter<MapState> emit,
  ) async {
    String lightStyleSource = 'assets/json/map_style.json';
    String darkStyleSource = 'assets/json/map_dark_style.json';
    String lightStyleDevSource = 'assets/json/map_style_dev.json';
    String darkStyleDevSource = 'assets/json/map_dark_style_dev.json';

    String? env = dotenv.env[Constant.envKey];

    late final String styleAssets;
    if (env == Constant.prodEnv && event.isDarkStyle) {
      styleAssets = darkStyleSource;
    } else if (env == Constant.prodEnv && !event.isDarkStyle) {
      styleAssets = lightStyleSource;
    } else if (env == Constant.devEnv && event.isDarkStyle) {
      styleAssets = darkStyleDevSource;
    } else {
      styleAssets = lightStyleDevSource;
    }

    if (state.mapStyleAssets == styleAssets) return;
    emit(state.copyWith(mapStyleAssets: styleAssets));
  }

  Future<void> _onFocusToMyLocationEvent(
    FocusToDestinationEvent event,
    Emitter<MapState> emit,
  ) async {
    // emit(state.copyWith(mapAction: MapActionType.focusMyLocation));
    emit(state.copyWith(trackCameraPosition: true));
    if (state.mapCtrl != null) {
      _focusDestinationUseCase.call(
        mapCtrl: state.mapCtrl!,
        desCoor: event.destination,
        bearing: event.bearing,
      );
    }
    await Future.delayed(Constant.animatedMapCameraDur + Durations.medium2);
    emit(state.copyWith(trackCameraPosition: false));
  }

  FutureOr<void> _onSetTrackingCameraPosEvent(
    UpdateTrackingCameraPositionEvent event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(trackCameraPosition: event.isEnable));
  }

  FutureOr<void> _onUpdateFollowingPointerEvent(
    UpdateFollowingPointerEvent event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(isFollowingPointer: event.isEnable));
  }

  FutureOr<void> _onSetMapCtrl(SetMapCtrlEvent event, Emitter<MapState> emit) {
    emit(state.copyWith(mapCtrl: event.mapCtrl));
  }

  FutureOr<void> _onUpdateCurrentHeadingEvent(
    UpdateCurrentHeadingEvent event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(curHeading: event.heading));
  }

  FutureOr<void> _onUpdateCurrentLocationEvent(
    UpdateCurrentLocationEvent event,
    Emitter<MapState> emit,
  ) {
    final TspMapController tspMapController = getIt.get();
    final snapped = SnapToRouteOptimization.snap(
      gps: event.coordinates,
      route: tspMapController.currentRoute,
    );

    // ✅ Update location cho smooth animation
    _smoothLocationUseCase.onLocationUpdate(snapped);
    emit(state.copyWith(curLocation: snapped));
  }

  // internal

  void _onListenCompass(CompassEvent event) {
    final heading = event.heading;
    if (heading == null || state.isFollowingPointer) {
      return;
    }

    if (state.curHeading == 0.0 || (heading - state.curHeading).abs() > 5) {
      add(UpdateCurrentHeadingEvent(heading));
    }
  }

  // public func

  @PostConstruct()
  void init() {
    add(const LoadMapStyleEvent());
  }

  void loadMapStyle({bool isDarkMode = false}) {
    add(LoadMapStyleEvent(isDarkStyle: isDarkMode));
  }

  void updateTrackingCameraPosition({required bool isEnable}) {
    add(UpdateTrackingCameraPositionEvent(isEnable: isEnable));
  }

  void updateFollowingPointer({required bool isEnable}) {
    if (state.isFollowingPointer == isEnable) return;
    add(UpdateFollowingPointerEvent(isEnable: isEnable));
  }

  void setMapCtrl(VietmapController mapCtrl) {
    add(SetMapCtrlEvent(mapCtrl));
  }

  void focusMyLocation({
    required LatLng myLocation,
    double bearing = 0.0,
    double tilt = 0.0,
  }) {
    add(FocusToDestinationEvent(destination: myLocation, bearing: bearing));
  }

  void focusToDestication({
    required LatLng desPos,
    double bearing = 0.0,
    double tilt = 0.0,
  }) {
    add(FocusToDestinationEvent(destination: desPos, bearing: bearing));
  }

  void setTrackingMode(
    TrackingMode mode, {
    LatLng? target,
    VoidCallback? onDistanceThresholdReached,
  }) async {
    AppLogger().log("⚙️ change location settings to: $mode");

    if (_smoothLocationUseCase.isRunning) {
      _smoothLocationUseCase.stop();
      await Future.delayed(const Duration(milliseconds: 100));
    }

    LocationManager.listenGeolocator(
      mode: mode,
      onPositionChanged: (pos) {
        LatLng newCoor = LatLng(pos.latitude, pos.longitude);
        add(UpdateCurrentLocationEvent(newCoor));

        if (pos.speed < 2) {
          updateFollowingPointer(isEnable: false);
        } else {
          updateFollowingPointer(isEnable: true);
          startSmoothLocation();
        }

        if ((state.curHeading - pos.heading).abs() > 10) {
          // add(UpdateCurrentHeadingEvent(pos.heading));
          _smoothHeadingUseCase.call(
            start: state.curHeading,
            target: pos.heading,
            onChanged: (newHeading) {
              add(UpdateCurrentHeadingEvent(newHeading));
            },
          );
        }
      },
    );

    if (mode == TrackingMode.navigation) {
      await Future.delayed(const Duration(milliseconds: 50));
      startSmoothLocation();
    }
  }

  void stopLocationListener() {
    LocationManager.removeListener();
  }

  void listenCompass() {
    _compassSub = FlutterCompass.events
        ?.throttleTime(const Duration(milliseconds: 200))
        .listen(_onListenCompass);
  }

  void stopCompassListener() {
    _compassSub?.cancel();
    _compassSub = null;
  }

  void startSmoothLocation() {
    if (_smoothLocationUseCase.isRunning) {
      return;
    }

    _smoothLocationUseCase.start(
      onMove: (LatLng pos) {
        // final tspMap = getIt<TspMapController>();

        CameraUpdate _update = CameraUpdate.newCameraPosition(
          CameraPosition(
            target: pos,
            bearing: state.curHeading,
            zoom:
                state.mapCtrl?.cameraPosition?.zoom ??
                Constant.defaultMapZoomValue,
            tilt: state.mapCtrl?.cameraPosition?.tilt ?? 0.0,
          ),
        );
        state.mapCtrl?.moveCamera(_update);
      },
    );
  }

  void stopSmoothLocation() {
    _smoothLocationUseCase.stop();
  }

  void stopSmoothHeading() {
    _smoothHeadingUseCase.stop();
  }

  void reset() {
    stopLocationListener();
    stopCompassListener();
    stopSmoothLocation();
    stopSmoothHeading();
  }
}

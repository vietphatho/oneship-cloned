import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/error_code.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/data/models/request/update_availability_status_request.dart';
import 'package:oneship_mobile/features/home/data/repository/home_repository.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_event.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_state.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _homeRepository;
  bool _isSocketConnected = false;
  bool get isSocketConnected => _isSocketConnected;

  // bool _isArrivedAtDestination = false;

  // LatLng? get currentLocation => LocationManager.currentLocation;

  int _indexBottom = 0;
  int get indexBottom => _indexBottom;

  DateTime? _lastSyncedTime;
  LatLng? _lastSyncedLocation;

  // double _lastHeading = 0.0;
  // double get lastHeading => _lastHeading;

  String get userId => getIt<UserManager>().currentUser!.id!;

  // StreamSubscription? _compassSub;

  HomeBloc(this._homeRepository)
    : super(HomeConnectionState(Resource.success(false))) {
    on<ChangeOperatingStatus>(_changeConnection);
    on<UpdateCoordinatesEvent>(_updateCoordinates);
    on<NavigateIndexBottomEvent>(_navigateIndexBottom);
    // on<UpdateUserHeading>(_updateUserHeading);
    // on<UpdateUserLocationEvent>(_updateUserLocation);
    on<HomeCheckingUserProfileEvent>(_onCheckUserProfile);
    on<HomeExportLogsEvent>(_onExportLogs);
  }

  // void _onListenCompass(CompassEvent event) {
  //   final heading = event.heading;
  //   if (heading == null || !_isSocketConnected) {
  //     return;
  //   }

  //   if (lastHeading == 0.0 || (heading - lastHeading).abs() > 15) {
  //     updateHeading(heading);
  //   }
  // }

  // void _updateUserHeading(UpdateUserHeading event, Emitter emit) {
  //   _lastHeading = event.heading;
  //   emit(UserHeadingState(_lastHeading));
  // }

  void _navigateIndexBottom(NavigateIndexBottomEvent event, Emitter emit) {
    _indexBottom = event.indexBottom;
    emit(IndexBottomState(_indexBottom));
  }

  void _changeConnection(ChangeOperatingStatus event, Emitter emit) async {
    if (event.isConnection) {
      emit(HomeConnectionState(Resource.loading()));

      AppLogger().log("📡 sync location to server (open connect socket)");
      final location = await LocationManager.getLocation();
      final response = await _homeRepository.updateShipperCoordinates(
        location!,
      );

      UpdateAvailabilityStatusRequest request =
          UpdateAvailabilityStatusRequest.create(
            status: event.isConnection,
            coordinates: location,
          );
      final updateAvailabilityResponse = await _homeRepository
          .updateAvalabilityStatus(request);

      if (response.state == Result.success &&
          updateAvailabilityResponse.state == Result.success) {
        _isSocketConnected = true;
        _lastSyncedLocation = location;
        _lastSyncedTime = DateTime.now();
        // _compassSub = FlutterCompass.events
        //     ?.throttleTime(const Duration(milliseconds: 3000))
        //     .listen(_onListenCompass);
        emit(HomeConnectionState(Resource.success(true)));
      } else {
        _isSocketConnected = false;
        emit(
          HomeConnectionState(
            Resource.error(
              ErrorCodeEnumExt.getMessage(response.errorCode) ??
                  response.message,
              0,
            ),
          ),
        );
      }
    } else {
      LocationManager.stopStream();
      // stopCompass();
      _isSocketConnected = false;

      UpdateAvailabilityStatusRequest request =
          UpdateAvailabilityStatusRequest.create(
            status: event.isConnection,
            coordinates: LocationManager.currentLocation,
          );
      _homeRepository.updateAvalabilityStatus(request);
      emit(HomeConnectionState(Resource.success(false)));
    }
  }

  // FutureOr<void> _updateUserLocation(
  //   UpdateUserLocationEvent event,
  //   Emitter<HomeState> emit,
  // ) {
  //   // final TspMapController tspMapController = getIt.get();
  //   final MapBloc mapBloc = getIt.get();
  //   final snapped = SnapToRouteOptimization.snap(
  //     gps: event.curPos,
  //     // route: tspMapController.currentRoute,
  //     route: mapBloc.state.currentRoute,
  //   );
  //   emit(UserLocationState(snapped));
  // }

  Future<void> _updateCoordinates(
    UpdateCoordinatesEvent event,
    Emitter emit,
  ) async {
    if(!_shouldSync(event.coordinates)) return;
    AppLogger().log("📡 sync location to server");
    final response = await _homeRepository.updateShipperCoordinates(
      event.coordinates,
    );

    if (response.state == Result.success) {
      _lastSyncedLocation = event.coordinates;
      _lastSyncedTime = DateTime.now();
    }
  }

  FutureOr<void> _onExportLogs(
    HomeExportLogsEvent event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeExportedLogsState(Resource.loading()));
    await AppLogger().shareLogByDate(event.date);
    emit(HomeExportedLogsState(Resource.success(null)));
  }

  FutureOr<void> _onCheckUserProfile(
    HomeCheckingUserProfileEvent event,
    Emitter<HomeState> emit,
  ) {
    UserManager userManager = getIt.get();
    CheckDocumentResult? data = userManager.documentResult;
    bool isActivated = userManager.currentUser?.userStatus == UserStatus.ACTIVE;

    emit(HomeCheckedUserProfileState(data: data, isActivated: isActivated));
    if (data != null && (data.isFull && isActivated)) {
      add(ChangeOperatingStatus(true));
    }
  }

  bool _shouldSync(LatLng newLoc) {
    final now = DateTime.now();

    if (_lastSyncedTime == null || _lastSyncedLocation == null) return true;

    // final distance = Geolocator.distanceBetween(
    //   oldLoc.latitude,
    //   oldLoc.longitude,
    //   newLoc.latitude,
    //   newLoc.longitude,
    // );

    // if (distance < Constant.minDistanceToSyncLoc) {
    //   return false;
    // }

    final timeDiff = now.difference(_lastSyncedTime!).inSeconds;

    return timeDiff >= Constant.minIntervalToSyncLoc;
  }

  void changeOnlineStatus(bool status) {
    if (status) {
      add(const HomeCheckingUserProfileEvent());
    } else {
      add(ChangeOperatingStatus(status));
    }
  }

  void redirectBottomNavigationView(int index) {
    add(NavigateIndexBottomEvent(index));
  }

  // void setTrackingMode(
  //   TrackingMode mode, {
  //   LatLng? target,
  //   VoidCallback? onDistanceThresholdReached,
  // }) async {
  //   AppLogger().log("⚙️ change location settings to: $mode");
  //   // _isArrivedAtDestination = false;

  //   LocationManager.listenGeolocator(
  //     mode: mode,
  //     onCameraUpdated: () {
  //       final tspMap = getIt<TspMapController>();

  //       // var currentHeading = tspMap.mapController?.cameraPosition?.bearing ?? 0;
  //       // final d = (_lastHeading - currentHeading + 180) % 360 - 180;
  //       // if (d.abs() < 3) return;

  //       tspMap.mapController?.animateCamera(
  //         CameraUpdate.newCameraPosition(
  //           CameraPosition(
  //             target: currentLocation!,
  //             bearing: 0,
  //             zoom:
  //                 tspMap.mapController?.cameraPosition?.zoom ??
  //                 Constant.defaultMapZoomValue,
  //             tilt: tspMap.mapController?.cameraPosition?.tilt ?? 0.0,
  //           ),
  //         ),
  //         duration: Constant.animatedMapCameraDur,
  //       );
  //     },
  //     onChanged: (oldLocation, newLocation) async {
  //       // add(UpdateUserLocationEvent(newLocation));
  //       if (_shouldSync(oldLocation, newLocation)) {
  //         add(UpdateCoordinatesEvent(newLocation));
  //       }

  //       // if (mode != TrackingMode.idle) {
  //       //   _keepCurrentLocationInsideMap(newLocation);
  //       // }

  //       // if (target != null && onDistanceThresholdReached != null) {
  //       //   final distance = Geolocator.distanceBetween(
  //       //     newLocation.latitude,
  //       //     newLocation.longitude,
  //       //     target.latitude,
  //       //     target.longitude,
  //       //   );

  //       //   if (distance <= Constant.limitDistance && !_isArrivedAtDestination) {
  //       //     _isArrivedAtDestination = true;
  //       //     AppLogger().log(
  //       //       "🎯 arrived at destination (distance: $distance m)",
  //       //     );
  //       //     onDistanceThresholdReached.call();
  //       //   }
  //       // }
  //     },
  //   );
  // }

  void updateShipperCoordinates(LatLng newLocation){
    add(UpdateCoordinatesEvent(newLocation));
  }

  void stopLocationListener() {
    LocationManager.removeListener();
  }

  // void stopCompass() {
  //   _compassSub?.cancel();
  //   _compassSub = null;
  // }

  // void updateHeading(double heading) {
  //   add(UpdateUserHeading(heading));
  // }

  void exportLog(DateTime date) {
    add(HomeExportLogsEvent(date));
  }
}

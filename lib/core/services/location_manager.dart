import 'dart:async';
import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/core/utils/logger.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class LocationManager {
  static LatLng? _currentLocation;
  static LatLng? get currentLocation => _currentLocation;

  static TrackingMode? _mode;
  static Function(LatLng oldLocation, LatLng newLocation)? _onChanged;
  static Function()? _onCameraUpdated;
  static bool _isBackground = false;

  static StreamSubscription<Position>? _positionStream;
  static LatLng? _targetLatLng;

  static double _totalDistanceMeters = 0.0;
  static double get totalDistanceMeters => _totalDistanceMeters;

  static Duration _movingTime = Duration.zero;
  static Duration get movingTime => _movingTime;

  static Position? _lastAccepted;
  // static DateTime? _lastMovingTime;

  static DateTime _lastUpdateMyLocation = DateTime.now();
  static double _lastUpdateDistance = 0.0;
  static double get lastUpdateDistance => _lastUpdateDistance;

  static void _calculateDistanceAndDuration(Position pos) {
    if (_lastAccepted == null) {
      _lastAccepted = pos;
      return;
    }

    final dt = pos.timestamp.difference(_lastAccepted!.timestamp).inSeconds;

    if (dt <= 0) return;

    final distance = Geolocator.distanceBetween(
      _lastAccepted!.latitude,
      _lastAccepted!.longitude,
      pos.latitude,
      pos.longitude,
    );

    final speed = pos.speed >= 0 ? pos.speed : distance / dt;

    // 1️⃣ Lọc đứng yên
    if (speed < 1.0) return;

    // 2️⃣ Lọc nhiễu GPS
    if (distance < 8) return;

    // 3️⃣ Lọc spike
    if (distance / dt > 45) return; // >160km/h

    // 4️⃣ Hợp lệ → cộng
    _totalDistanceMeters += distance;
    _movingTime += Duration(seconds: dt);

    _lastAccepted = pos;
    // _lastMovingTime = pos.timestamp;location
  }

  static Future<LatLng?> getLocation({
    int timeOut = 5,
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings(); // mở cài đặt GPS
      return Future.error('GPS chưa được bật');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Quyền truy cập vị trí bị từ chối');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Quyền vị trí bị từ chối vĩnh viễn');
    }
    final LocationSettings locationSettings = LocationSettings(
      accuracy: accuracy,
      timeLimit: Duration(seconds: timeOut),
    );
    Position? last = await Geolocator.getLastKnownPosition();
    if (last != null) {
      _currentLocation = LatLng(last.latitude, last.longitude);
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
      _currentLocation = LatLng(pos.latitude, pos.longitude);
    } catch (e) {
      logger.e(e);
    }

    return _currentLocation;
  }

  static void listenGeolocator({
    Function(LatLng oldLocation, LatLng newLocation)? onChanged,
    Function()? onCameraUpdated,
    TrackingMode mode = TrackingMode.idle,
    bool isBackground = false,
  }) async {
    // if (_mode == mode && _isBackground == isBackground) return;

    late LocationSettings locationSettings;
    if (Platform.isIOS) {
      locationSettings =
          isBackground
              ? mode.appleBackgroundLocationSettings
              : mode.appleLocationSettings;
    } else {
      locationSettings =
          isBackground
              ? mode.androidBackgroundLocationSettings
              : mode.androidLocationSettings;
    }

    _mode = mode;
    _onChanged = onChanged;
    _onCameraUpdated = onCameraUpdated;
    _isBackground = isBackground;

    await _positionStream?.cancel();
    _positionStream = null;
    _positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((pos) async {
      AppLogger().log(
        "📌 tracking location",
        detail:
            "mode: $mode; is_background: $isBackground; lat: ${pos.latitude}, long: ${pos.longitude}",
      );
      var oldLocation = _currentLocation;
      _currentLocation = LatLng(pos.latitude, pos.longitude);

      onChanged?.call(oldLocation!, _currentLocation!);

      _lastUpdateDistance += Geolocator.distanceBetween(
        oldLocation!.latitude,
        oldLocation.longitude,
        currentLocation!.latitude,
        currentLocation!.longitude,
      );

      if (_lastUpdateDistance > 200) {
        _lastUpdateDistance = 0;
        onCameraUpdated?.call();
      }

      if (mode == TrackingMode.navigation) {
        // if (pos.speed > Constant.minSpeedToUpdatePos &&
        //     DateTime.now().difference(_lastUpdateMyLocation).inSeconds >
        //         Constant.minTimeUpdatePos) {

        //   _lastUpdateMyLocation = DateTime.now();
        //   onCameraUpdated?.call();
        // }

        _calculateDistanceAndDuration(pos);
      }
    });
  }

  static void switchToBackgroundSettings() {
    if (_mode == null) return;

    listenGeolocator(
      onChanged: _onChanged,
      onCameraUpdated: _onCameraUpdated,
      mode: _mode ?? TrackingMode.idle,
      isBackground: true,
    );
  }

  static void switchToForegroundSettings() {
    if (_mode == null) return;

    listenGeolocator(
      onChanged: _onChanged,
      onCameraUpdated: _onCameraUpdated,
      mode: _mode ?? TrackingMode.idle,
      isBackground: false,
    );
  }

  static Future<void> removeListener() async {
    await _positionStream?.cancel();
  }

  static void stopStream() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  static void updateTargetLatLng(LatLng? targetLatLng) {
    _targetLatLng = targetLatLng;
  }

  static int _calculatorDistance(LatLng start, LatLng end) {
    return Geolocator.distanceBetween(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    ).round();
  }

  static Future<bool> hasDistanceArrived() async {
    if (_targetLatLng == null) return true;

    // int distanceLastWaypoints = calculatorDistance(
    //   _currentLocation!,
    //   _lastWaypoint!,
    // );

    // int distanceTarget = calculatorDistance(_lastWaypoint!, _targetLatLng!);

    await getLocation(accuracy: LocationAccuracy.best);

    int distanceFromUserToTarget = _calculatorDistance(
      _currentLocation!,
      _targetLatLng!,
    );

    // int totalDistance = distanceLastWaypoints + distanceTarget;
    logger.d(distanceFromUserToTarget);
    if (distanceFromUserToTarget <= Constant.limitDistance) return true;

    return false;
  }

  static void setCurrentLocation(LatLng location) {
    _currentLocation = location;
  }

  static void updateTotalDistanceAndDuration() {
    SecureStorage.getSecureData(KeyStorage.totalDistanceKey).then((current) {
      double totalDistance = 0.0;
      totalDistance =
          (double.tryParse(current ?? "0") ?? 0.0) + _totalDistanceMeters;
      SecureStorage.setSecureData(
        KeyStorage.totalDistanceKey,
        totalDistance.toString(),
      );
      _totalDistanceMeters = 0.0;
    });

    SecureStorage.getSecureData(KeyStorage.totalDurationKey).then((current) {
      int totalDur = 0;
      totalDur = (int.tryParse(current ?? "0") ?? 0) + _movingTime.inSeconds;
      SecureStorage.setSecureData(
        KeyStorage.totalDurationKey,
        totalDur.toString(),
      );
      _movingTime = Duration.zero;
    });
  }
}

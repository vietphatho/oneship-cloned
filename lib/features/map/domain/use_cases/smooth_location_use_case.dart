import 'dart:async';
import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

typedef CameraMoveCallback = void Function(LatLng position);

@lazySingleton
class SmoothLocationUseCase {
  // ===== CONFIG =====
  final double kalmanK = 0.25;
  final double lerpFactor = 0.08; // ↑ Từ 0.1 → 0.15 (mượt hơn)
  final double predictionTime = 1.0;
  final int fps = 4; // ↑ Từ 20 → 60 (mượt hơn, không lag)
  final double minDistance = 2.0;
  final double minVelocity = 0.5;

  late CameraMoveCallback onMove;

  // ===== STATE =====
  LatLng? _rawPrev;
  LatLng? _filtered;
  LatLng? _target;
  LatLng? _current;

  double _velocityLat = 0;
  double _velocityLng = 0;

  DateTime? _lastUpdateTime;
  Timer? _timer;

  bool _isMoving = false; // ✅ Default false
  bool _isStarted = false; // ✅ Thêm flag để track trạng thái

  bool get isRunning => _timer != null && _timer!.isActive;

  // ===== START =====
  void start({required CameraMoveCallback onMove}) {
    if (_isStarted) return; // ✅ Tránh start nhiều lần

    _isStarted = true;
    _isMoving = false; // ✅ Reset flag
    this.onMove = onMove;

    final frameDuration = Duration(milliseconds: (1000 / fps).round());

    _timer = Timer.periodic(frameDuration, (_) {
      _tick();
    });

    AppLogger().log("✅ SmoothLocationUseCase started (${fps}fps)");
  }

  void stop() {
    if (!_isStarted) return; // ✅ Tránh stop khi không chạy

    _timer?.cancel(); // ✅ Cancel timer
    _timer = null; // ✅ Set null

    _isStarted = false;
    _isMoving = false;

    _rawPrev = null;
    _filtered = null;
    _target = null;
    _current = null;
    _lastUpdateTime = null;

    AppLogger().log("🛑 SmoothLocationUseCase stopped");
  }

  // ===== GPS UPDATE =====
  void onLocationUpdate(LatLng newRaw) {
    if (!_isStarted) return; // ✅ Bỏ qua nếu chưa start

    final now = DateTime.now();

    if (_lastUpdateTime == null) {
      _init(newRaw, now);
      return;
    }

    final dt = now.difference(_lastUpdateTime!).inMilliseconds / 1000.0;
    _lastUpdateTime = now;

    if (dt <= 0) return;

    // 1. Kalman-lite
    final filtered = _kalmanLite(newRaw);

    // 2. Threshold distance
    final dist = _distanceInMeters(_filtered!, filtered);
    if (dist < minDistance) {
      return;
    }

    // 3. Velocity
    _velocityLat = (filtered.latitude - _filtered!.latitude) / dt;
    _velocityLng = (filtered.longitude - _filtered!.longitude) / dt;

    final velocity =
        sqrt(_velocityLat * _velocityLat + _velocityLng * _velocityLng) *
        111000;

    // 4. Pause khi đứng yên
    _isMoving = velocity > minVelocity; // ✅ Update flag

    if (!_isMoving) {
      AppLogger().log("⏸️ Đứng yên, dừng animation");
      return; // ✅ Dừng ngay khi đứng yên
    }

    _filtered = filtered;

    // 5. Prediction
    _target = LatLng(
      filtered.latitude + _velocityLat * predictionTime,
      filtered.longitude + _velocityLng * predictionTime,
    );

    AppLogger().log(
      "📍 Location update: velocity=${velocity.toStringAsFixed(2)}m/s, moving=$_isMoving",
    );
  }

  // ===== INTERNAL =====

  void _init(LatLng pos, DateTime now) {
    _rawPrev = pos;
    _filtered = pos;
    _target = pos;
    _current = pos;
    _lastUpdateTime = now;
    _isMoving = false;
  }

  LatLng _kalmanLite(LatLng raw) {
    if (_filtered == null) return raw;

    return LatLng(
      _filtered!.latitude + kalmanK * (raw.latitude - _filtered!.latitude),
      _filtered!.longitude + kalmanK * (raw.longitude - _filtered!.longitude),
    );
  }

  void _tick() {
    // ✅ Kiểm tra: nếu chưa start hoặc không moving → bỏ qua
    if (!_isStarted || !_isMoving) return;

    if (_current == null || _target == null) return;

    _current = LatLng(
      _lerp(_current!.latitude, _target!.latitude, lerpFactor),
      _lerp(_current!.longitude, _target!.longitude, lerpFactor),
    );

    try {
      onMove(_current!);
    } catch (e) {
      AppLogger().log("❌ Error in onMove callback: $e");
    }
  }

  double _lerp(double a, double b, double t) {
    return a + (b - a) * t;
  }

  double _distanceInMeters(LatLng a, LatLng b) {
    const R = 6371000;

    final dLat = (b.latitude - a.latitude) * pi / 180;
    final dLon = (b.longitude - a.longitude) * pi / 180;

    final lat1 = a.latitude * pi / 180;
    final lat2 = b.latitude * pi / 180;

    final h =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);

    return 2 * R * atan2(sqrt(h), sqrt(1 - h));
  }
}

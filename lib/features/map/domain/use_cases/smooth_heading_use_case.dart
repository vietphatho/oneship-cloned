import 'dart:async';
import 'dart:math';

import 'package:injectable/injectable.dart';

@lazySingleton
class SmoothHeadingUseCase {
  Timer? _headingTimer;

  double? _currentDisplayedHeading;

  final double degreePerStep = 4.0;

  Future<void> call({
    required double start,
    required double target,
    Function(double newHeading)? onChanged,
  }) async {
    _headingTimer?.cancel();

    double startHeading = _currentDisplayedHeading ?? start;

    // Tính góc quay ngắn nhất
    double delta = (target - startHeading) % 360;

    if (delta > 180) {
      delta -= 360;
    }

    final absDelta = delta.abs();

    final stepCount = max(
      1,
      min(
        20, // tránh tạo quá nhiều tick
        (absDelta / degreePerStep).ceil(),
      ),
    );

    // Tổng thời gian animation phụ thuộc độ lệch góc
    final totalDurationMs = (absDelta * 5).clamp(150, 800).toInt();

    // Interval động
    final intervalMs = (totalDurationMs / stepCount).round().clamp(16, 100);

    int currentStep = 0;

    _headingTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      currentStep++;

      final t = currentStep / stepCount;

      final heading = _lerpAngle(startHeading, target, t);

      _currentDisplayedHeading = heading;

      onChanged?.call(heading);

      if (currentStep >= stepCount) {
        _currentDisplayedHeading = null;
        timer.cancel();
      }
    });
  }

  double _lerpAngle(double start, double end, double t) {
    double delta = (end - start) % 360;

    if (delta > 180) {
      delta -= 360;
    }

    return (start + delta * t + 360) % 360;
  }

  void stop() {
    _headingTimer?.cancel();
    _currentDisplayedHeading = null;
  }
}

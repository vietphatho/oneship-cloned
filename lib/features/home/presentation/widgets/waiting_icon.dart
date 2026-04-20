import 'dart:math';

import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class WaitingIcon extends StatefulWidget {
  final double size;
  final Color color;
  final void Function()? onTap;

  const WaitingIcon({
    super.key,
    this.size = 60,
    this.color = Colors.white,
    this.onTap,
  });

  @override
  State<WaitingIcon> createState() => _WaitingIconState();
}

class _WaitingIconState extends State<WaitingIcon>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController controller;
  final Duration activeDuration = const Duration(seconds: 3);
  bool _runningLoop = true;
  bool _loopStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller = AnimationController(vsync: this, duration: activeDuration);
    _startLoop();
  }

  Future<void> _startLoop() async {
    if (_loopStarted) return;
    _loopStarted = true;
    while (mounted && _runningLoop) {
      try {
        await controller.forward(from: 0.0);
      } catch (_) {
        break; // controller disposed
      }
      if (!mounted || !_runningLoop) break;
    }
    _loopStarted = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _runningLoop = false;
      _loopStarted = false;
      controller.stop();
    } else if (state == AppLifecycleState.resumed) {
      if (!_runningLoop) {
        _runningLoop = true;
        _startLoop();
      }
    }
  }

  @override
  void dispose() {
    _runningLoop = false;
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomAnimatedPressableWidget(
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: ClipOval(
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _WavePainter(
              animation: controller,
              color: AppColors.success.valueOpacity(0.7),
            ),
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  _WavePainter({required this.animation, required this.color})
    : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    double progress = animation.value;

    // stroke width and max radius that fit inside the circle
    const double strokeWidth = 5.0;
    final double maxRadius = (min(size.width, size.height) / 2) - strokeWidth;

    // draw 3 staggered rings, progress offset so they expand in sequence
    for (int i = 0; i < 3; i++) {
      // stagger each ring by 1/3
      final double offset = i / 3;
      final double ringProgress = ((progress + offset) % 1.0);
      final double radius = ringProgress * maxRadius;
      final double opacity = (1.0 - ringProgress).clamp(0.0, 1.0) * 0.9;

      final paint =
          Paint()
            ..color = color.valueOpacity(opacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth;

      // ensure we don't draw when radius is effectively zero
      if (radius > 0.5) {
        canvas.drawCircle(center, radius, paint);
      }
    }

    // central dot (kept inside)
    final fillPaint = Paint()..color = color;
    final double dotRadius = max(4.0, maxRadius * 0.12);
    canvas.drawCircle(center, dotRadius, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.animation != animation || oldDelegate.color != color;
}

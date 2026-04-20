import 'dart:async';

import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/timer_controller.dart';

class CircularCoundown extends StatefulWidget {
  final int timeoutSeconds;
  final Function()? onTimeout;
  final TimerController? timerController;

  const CircularCoundown({
    super.key,
    required this.timeoutSeconds,
    this.onTimeout,
    this.timerController,
  });

  @override
  State<CircularCoundown> createState() => _CircularCoundownState();
}

class _CircularCoundownState extends State<CircularCoundown>
    with TickerProviderStateMixin {
  AnimationController? _animController;
  Timer? _ticker;
  int _remaining = 0;
  double progress = 1.0;

  final double _timerSize = 48.0;
  final double _strokeWidth = 4.0;

  String get countText {
    return "$_remaining";
  }

  @override
  void initState() {
    super.initState();
    _setup();
  }

  @override
  void didUpdateWidget(covariant CircularCoundown oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If controller instance changed or timeout changed, re-setup without restarting
    if (oldWidget.timerController != widget.timerController ||
        oldWidget.timeoutSeconds != widget.timeoutSeconds) {
      _tearDown();
      _setup();
    }
  }

  void _setup() {
    // If external controller provided -> poll its remaining value so widget doesn't restart timer on rebuild
    if (widget.timerController != null) {
      try {
        _remaining = widget.timerController!.remaining;
      } catch (_) {
        _remaining = widget.timeoutSeconds;
      }

      // update progress initially
      progress = (_remaining > 0) ? (_remaining / widget.timeoutSeconds) : 0.0;

      // Poll every 200ms for smooth progress; can be 1s if coarse update acceptable
      _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final prev = _remaining;
        int newRemaining;
        try {
          newRemaining = widget.timerController!.remaining;
        } catch (_) {
          newRemaining = _remaining - 1;
        }
        if (newRemaining != prev) {
          setState(() {
            _remaining = newRemaining;
            progress =
                (_remaining > 0) ? (_remaining / widget.timeoutSeconds) : 0.0;
          });
        } else {
          // still update progress to animate smooth shrinking even if integer remaining unchanged
          setState(() {
            progress =
                (_remaining > 0) ? (_remaining / widget.timeoutSeconds) : 0.0;
          });
        }

        if (_remaining <= 0) {
          widget.onTimeout?.call();
          _ticker?.cancel();
        }
      });
    } else {
      // internal animation controller handles timing and progress; keeps local running state
      _animController = AnimationController(
        vsync: this,
        duration: Duration(seconds: widget.timeoutSeconds),
      );

      // start reverse animation from 1.0 -> 0.0
      _animController!.value = 1.0;
      _animController!.reverse(from: 1.0);

      _animController!.addListener(_handleProgress);
      // initialize remaining for display
      _remaining = widget.timeoutSeconds;
    }
  }

  void _handleProgress() {
    if (_animController == null) return;
    final controller = _animController!;
    if (controller.isAnimating) {
      setState(() {
        progress = controller.value;
        // compute remaining seconds based on duration * value
        final remainingDuration =
            controller.duration != null
                ? (controller.duration! * controller.value)
                : Duration.zero;
        _remaining = remainingDuration.inSeconds;
      });
    } else {
      setState(() {
        progress = 0;
        _remaining = 0;
      });
      widget.onTimeout?.call();
    }
  }

  void _tearDown() {
    _ticker?.cancel();
    _ticker = null;
    _animController?.removeListener(_handleProgress);
    _animController?.dispose();
    _animController = null;
  }

  @override
  void dispose() {
    _tearDown();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        boxShadow: [BoxShadow(color: Color(0x0F000000), blurRadius: 4.0)],
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(AppDimensions.xxxSmallSpacing),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(3.14159),
            child: SizedBox(
              width: _timerSize + _strokeWidth,
              height: _timerSize + _strokeWidth,
              child: CircularProgressIndicator(
                color: AppColors.appColor,
                value: progress.clamp(0.0, 1.0),
                strokeCap: StrokeCap.round,
                strokeWidth: _strokeWidth,
              ),
            ),
          ),
          AnimatedBuilder(
            // use animController as animation if available, otherwise a dummy AlwaysStoppedAnimation
            animation: _animController ?? const AlwaysStoppedAnimation(0.0),
            builder: (context, child) {
              return Container(
                width: _timerSize,
                height: _timerSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100),
                ),
                alignment: Alignment.center,
                child: CustomText(
                  text: countText.toString(),
                  color: AppColors.appColor,
                  bold: true,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

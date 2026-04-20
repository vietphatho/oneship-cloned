import 'dart:async';

import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/routes/app_navigator.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomToast {
  /// text of type [String] display on toast
  String? text;

  /// defines the duration of time toast display over screen
  int? toastDuration;

  /// defines the background color of the toast
  Color? backgroundColor;

  /// defines the test style of the toast text
  TextStyle? textStyle;

  /// defines the border radius of the toast
  double? toastBorderRadius;

  /// defines the border of the toast
  Border? border;

  /// defines the trailing widget of the toast
  late Widget trailing;

  static BuildContext get context => AppNavigator.globalContext;
  // ignore: type_annotate_public_apis, always_declare_return_types
  static showToast(
    text, {
    toastDuration,
    backgroundColor = AppColors.success,
    textStyle = const TextStyle(fontSize: 16, color: Colors.white),
    toastBorderRadius = 4.0,
    border,
    trailing,
  }) {
    ToastView.dismiss();
    ToastView.createView(
      context,
      text,
      toastDuration,
      backgroundColor,
      textStyle,
      toastBorderRadius,
      border,
      trailing,
    );
  }
}

class ToastView {
  static final ToastView _instance = ToastView._internal();
  // ignore: sort_constructors_first
  factory ToastView() => _instance;
  // ignore: sort_constructors_first
  ToastView._internal();

  static OverlayState? overlayState;
  static OverlayEntry? _overlayEntry;
  static bool _isVisible = false;

  // ignore: avoid_void_async
  static void createView(
    BuildContext context,
    String? text,
    int? toastDuration,
    Color backgroundColor,
    TextStyle textStyle,
    double toastBorderRadius,
    Border? border,
    // ignore: type_annotate_public_apis
    trailing,
  ) async {
    overlayState = Overlay.of(context, rootOverlay: false);

    final Widget toastChild = ToastCard(
      Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.grey300.valueOpacity(0.5),
          borderRadius: BorderRadius.circular(toastBorderRadius),
          border: border,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child:
            trailing == null
                ? CustomText(text: text, textStyle: textStyle)
                : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CustomText(text: text, textStyle: textStyle),
                    ),
                    const SizedBox(width: 6),
                    trailing,
                  ],
                ),
      ),
      Duration(seconds: toastDuration ?? 2),
      fadeDuration: 500,
    );

    _overlayEntry = OverlayEntry(
      builder: (BuildContext context) => _showWidgetBasedOnPosition(toastChild),
    );

    _isVisible = true;
    overlayState!.insert(_overlayEntry!);
    await Future.delayed(Duration(seconds: toastDuration ?? 3));
    await dismiss();
  }

  static Positioned _showWidgetBasedOnPosition(Widget child) {
    return Positioned(
      bottom: kToolbarHeight + AppDimensions.mediumSpacing,
      left: AppDimensions.mediumSpacing,
      right: AppDimensions.mediumSpacing,
      child: child,
    );
  }

  static Future<void> dismiss() async {
    if (!_isVisible) {
      return;
    }
    _isVisible = false;
    _overlayEntry?.remove();
  }
}

class ToastCard extends StatefulWidget {
  const ToastCard(
    this.child,
    this.duration, {
    super.key,
    this.fadeDuration = 500,
  });

  final Widget child;
  final Duration duration;
  final int fadeDuration;

  @override
  State<ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<ToastCard>
    with SingleTickerProviderStateMixin {
  void showAnimation() {
    _animationController!.forward();
  }

  void hideAnimation() {
    _animationController!.reverse();
    _timer?.cancel();
  }

  AnimationController? _animationController;
  late Animation _fadeAnimation;

  Timer? _timer;
  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.fadeDuration),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeIn,
    );
    super.initState();

    showAnimation();
    _timer = Timer(widget.duration, hideAnimation);
  }

  @override
  void deactivate() {
    _timer?.cancel();
    _animationController!.stop();
    super.deactivate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _fadeAnimation as Animation<double>,
    child: Center(
      child: Material(color: Colors.transparent, child: widget.child),
    ),
  );
}

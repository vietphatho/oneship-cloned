import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomCameraOverlay extends CustomPainter {
  final double width;
  final double height;
  CustomCameraOverlay({required this.width, required this.height});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.valueOpacity(0.6);
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final hole = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: width,
      height: height,
    );
    final path = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect),
      Path()
        ..addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(16))),
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

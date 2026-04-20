import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';

class CustomIndicator extends StatelessWidget {
  final double? dotWidth;
  final Color? dotColor;
  final Color? dotColor2;
  const CustomIndicator({
    super.key,
    required this.currentIndex,
    required this.length,
    this.dotWidth,
    this.dotColor,
    this.dotColor2,
  });

  final int currentIndex;
  final int length;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i <= length; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: 8,
            width: currentIndex == i ? dotWidth ?? 20 : 8,
            decoration: BoxDecoration(
              color:
                  currentIndex == i
                      ? dotColor ?? AppColors.appColor
                      : dotColor2 ?? Colors.white,
              borderRadius: BorderRadius.circular(50),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/routes/app_navigator.dart';

class TextSize {
  static double h1 = getFontSize() + 10;
  static double h2 = getFontSize() + 8;
  static double h3 = getFontSize() + 6;
  static double title = getFontSize() + 4;
  static double h4 = getFontSize() + 2;
  static double p = getFontSize();
  static double text = getFontSize() - 2;
  static double small = getFontSize() - 4;
  static double extraSmall = getFontSize() - 6;

  static double getFontSize() {
    double fontSize;
    final pixelRatio =
        MediaQuery.of(
          AppNavigator.globalKey.currentState!.context,
        ).devicePixelRatio;

    if (pixelRatio <= 1.5) {
      fontSize = 14;
    } else if (pixelRatio > 1.5 && pixelRatio < 3) {
      fontSize = 15;
    } else {
      fontSize = 16;
    }

    return fontSize;
  }
}

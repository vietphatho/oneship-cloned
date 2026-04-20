import 'package:oneship_mobile/core/base/base_import_components.dart';

class CustomText extends StatelessWidget {
  final String? text;
  final bool bold;
  final Color? color;
  final double? size;
  final bool onLiquidGlass;

  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final int? maxLine;
  final TextStyle? textStyle;

  final TextDecoration? decoration;
  final FontWeight? fontWeight;
  final FontStyle? fontStyle;
  final List<Shadow>? shadows;

  const CustomText({
    super.key,
    required this.text,
    this.bold = false,
    this.color,
    this.size,
    this.fontWeight,
    this.textAlign,
    this.fontStyle,
    this.maxLine,
    this.overflow,
    this.textStyle,
    this.decoration,
    this.shadows,
    this.onLiquidGlass = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      textScaler: TextScaler.noScaling,
      text == null || text.toString() == "" ? "" : text.toString(),
      maxLines: maxLine,
      overflow: overflow,
      textAlign: textAlign,
      style: (textStyle ?? AppTextStyles.defaultTextStyle).copyWith(
        decoration: decoration,
        decorationColor: color,
        decorationThickness: 0.5,
        color: color,
        fontSize: size,
        fontStyle: fontStyle,
        fontWeight: bold ? FontWeight.bold : fontWeight,
        fontFamily: AppTextStyles.fontFamily,
        shadows:
            onLiquidGlass
                ? [
                  const Shadow(color: AppColors.neutral9, blurRadius: 24),
                  const Shadow(color: Colors.white, blurRadius: 40),
                ]
                : shadows,
      ),
    );
  }
}

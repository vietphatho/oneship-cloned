import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomButton extends StatelessWidget {
  final Function()? onPressed;
  final String label;

  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;

  final bool isDisable;
  final Widget? child;
  final double? height;

  const CustomButton({
    super.key,
    required this.onPressed,
    this.label = "",
    this.backgroundColor,
    this.isDisable = false,
    this.child,
    this.height = 56.0,
    this.borderColor,
    this.textColor,
  });

  static final double _defaultHeightButton = 56.0;

  factory CustomButton.primaryButton({
    Key? key,
    required String label,
    Function()? onPressed,
    final double? height,
  }) => CustomButton(
    label: label,
    onPressed: onPressed,
    height: height ?? _defaultHeightButton,
    textColor: Colors.white,
  );

  factory CustomButton.secondaryButton({
    Key? key,
    required String label,
    Function()? onPressed,
    final double? height,
  }) {
    return CustomButton(
      label: label,
      onPressed: onPressed,
      height: height ?? _defaultHeightButton,
      backgroundColor: Colors.white,
      textColor: AppColors.neutral4,
      borderColor: AppColors.neutral7,
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);
    var colorScheme = AppTheme.getColorScheme(context);

    return CustomAnimatedPressableWidget(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
        if (isDisable) return;
        onPressed?.call();
      },
      child:
          child ??
          Container(
            height: height,
            padding: AppDimensions.xSmallPaddingHorizontal,
            width: AppDimensions.getSize(context).width,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color:
                  onPressed == null || isDisable
                      ? isDarkMode
                          ? AppColors.neutral2
                          : AppColors.neutral8
                      : backgroundColor ?? colorScheme.primary,
              borderRadius: AppDimensions.smallBorderRadius,
              border:
                  borderColor != null ? Border.all(color: borderColor!) : null,
            ),
            child: CustomText(
              text: label,
              textAlign: TextAlign.center,
              color:
                  onPressed == null || isDisable
                      ? AppColors.neutral6
                      : textColor ?? Colors.white,
              bold: true,
            ),
          ),
    );
  }
}

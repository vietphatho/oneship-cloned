import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';

class CustomConfirmButton extends StatefulWidget {
  final String label;
  final Function()? onDragged;
  final Color? color;
  final Color? borderColor;
  final Color textColor;
  final double maxDrag;
  const CustomConfirmButton({
    super.key,
    this.label = "",
    this.onDragged,
    this.color,
    this.borderColor,
    this.textColor = Colors.black,
    this.maxDrag = 0,
  });

  @override
  State<CustomConfirmButton> createState() => _CustomConfirmButtonState();

  factory CustomConfirmButton.enabled({
    String label = "slide",
    Function()? onDragged,
    Color? color,
    double maxDrag = 0,
  }) {
    return CustomConfirmButton(
      label: label,
      onDragged: onDragged,
      color: Colors.white,
      borderColor: AppColors.appColor,
      maxDrag: maxDrag,
    );
  }

  factory CustomConfirmButton.disabled({String label = "slide"}) {
    return CustomConfirmButton(
      label: label,
      onDragged: null,
      color: AppColors.grey200,
      borderColor: AppColors.grey300,
      textColor: AppColors.grey400,
    );
  }
}

class _CustomConfirmButtonState extends State<CustomConfirmButton> {
  double dragPosition = 0.0;

  final double buttonWidth = AppDimensions.getScreenWidth();
  final double handleSize = 44;
  final double padding = AppDimensions.xxSmallSpacing;
  @override
  Widget build(BuildContext context) {
    // final progress = (dragPosition / maxDrag).clamp(0.0, 1.0);

    return Stack(
      children: [
        Container(
          width: buttonWidth,
          height: AppDimensions.heightButton,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: widget.color,
            border: Border.all(color: AppColors.grey300, width: 1),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Center(
            child: CustomText(
              text: widget.label,
              color: widget.textColor,
              bold: true,
            ),
          ),
        ),

        Positioned(
          left: 0,
          bottom: 0,
          top: 0,
          child: Container(
            width: handleSize + padding * 2 + dragPosition,
            margin: const EdgeInsets.all(2),
            decoration:
                dragPosition != 0
                    ? BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFC58C), AppColors.appColor],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    )
                    : null,
          ),
        ),
        Positioned(
          bottom: 0,
          top: 0,
          left: padding + dragPosition,
          child: GestureDetector(
            onHorizontalDragUpdate: (details) {
              if (widget.onDragged == null) return;
              setState(() {
                dragPosition += details.delta.dx;
                dragPosition = dragPosition.clamp(0, widget.maxDrag);
              });
            },
            onHorizontalDragEnd: (_) {
              if (dragPosition >= widget.maxDrag * 0.9) {
                widget.onDragged?.call();
                setState(() => dragPosition = 0);
              } else {
                setState(() => dragPosition = 0);
              }
            },
            child: Container(
              width: handleSize,
              height: handleSize,
              alignment: Alignment.center,
              margin: AppDimensions.xxxSmallPaddingAll,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.borderColor ?? AppColors.appColor,
                  width: 1,
                ),
                color: Colors.white,
              ),
              child: SvgPicture.asset(
                ImagePath.iconDirect,
                width: AppDimensions.mediumIconSize,
                height: AppDimensions.mediumIconSize,
                fit: BoxFit.contain,
                colorFilter: ColorFilter.mode(
                  widget.borderColor ?? Colors.transparent,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

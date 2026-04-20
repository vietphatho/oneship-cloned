import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/app_spacing.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_text_style.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomShippingStatus extends StatelessWidget {
  final String status;
  final Color? color;
  final String address;
  const CustomShippingStatus({
    super.key,
    this.status = "",
    this.color,
    this.address = "",
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.circle, color: color, size: 10),
            AppSpacing.horizontal(AppDimensions.xSmallSpacing),
            CustomText(
              text: status,
              textStyle: AppTextStyles.bodyMedium,
              color:
                  AppTheme.isDarkMode(context)
                      ? AppColors.neutral6
                      : AppColors.neutral4,
            ),
          ],
        ),
        AppSpacing.vertical(AppDimensions.xxSmallSpacing),
        CustomText(
          text: address,
          textStyle: AppTextStyles.bodyLarge,
          color: AppTheme.getColorScheme(context).onSurfaceVariant,
        ),
      ],
    );
  }
}

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';

class PackageScanningButton extends StatelessWidget {
  const PackageScanningButton({
    super.key,
    required this.label,
    this.onTap,
    this.iconPath,
  });

  final String label;
  final void Function()? onTap;
  final String? iconPath;

  @override
  Widget build(BuildContext context) {
    return CustomAnimatedPressableWidget(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.neutral9,
          borderRadius: AppDimensions.mediumBorderRadius,
          border: Border.all(color: AppColors.neutral8),
        ),
        padding: AppDimensions.xSmallPaddingAll,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            SvgPicture.asset(
              iconPath ?? "assets/icons/ic_package_scanning.svg",
              width: AppDimensions.smallIconSize,
            ),
            AppSpacing.vertical(AppDimensions.xxSmallSpacing),
            CustomText(
              text: label,
              textStyle: AppTextStyles.labelMedium,
              color: AppColors.neutral3,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/consts/income_statistic_report_enum.dart';

class SegmentedTabBar extends StatelessWidget {
  const SegmentedTabBar({super.key, required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.xSmallSpacing,
      ),
      child: Row(
        children:
            StatisticReportType.values
                .mapIndexed(
                  (index, type) => Expanded(
                    child: _IncomeStatisticReportTabButton(
                      label: type.name.tr(),
                      isSelected: controller.index == index,
                      onTap: () => controller.animateTo(index),
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }
}

class _IncomeStatisticReportTabButton extends StatelessWidget {
  const _IncomeStatisticReportTabButton({
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _getBackgroundColor(
            isDarkMode: isDarkMode,
            isSelected: isSelected,
          ),
          borderRadius: AppDimensions.largeBorderRadius,
        ),
        margin: AppDimensions.xxxSmallPaddingHorizontal,
        padding: AppDimensions.xSmallPaddingAll,
        child: CustomText(
          text: label,
          textStyle: AppTextStyles.titleMedium,
          textAlign: TextAlign.center,
          color: _getTextColor(isDarkMode: isDarkMode, isSelected: isSelected),
        ),
      ),
    );
  }

  Color _getBackgroundColor({
    required bool isDarkMode,
    required bool isSelected,
  }) {
    if (isDarkMode) {
      return isSelected ? AppColors.neutral4 : AppColors.neutral2;
    } else {
      return isSelected ? AppColors.neutral7 : AppColors.neutral9;
    }
  }

  Color _getTextColor({required bool isDarkMode, required bool isSelected}) {
    if (isDarkMode) {
      return isSelected ? Colors.white : AppColors.neutral4;
    } else {
      return isSelected ? AppColors.neutral3 : AppColors.neutral6;
    }
  }
}

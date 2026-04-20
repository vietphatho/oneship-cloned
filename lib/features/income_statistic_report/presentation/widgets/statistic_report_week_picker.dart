import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/week_of_month.dart';

class StatisticReportWeekPicker extends StatelessWidget {
  const StatisticReportWeekPicker({
    super.key,
    required this.weekList,
    required this.selectedWeek,
    this.onSelectedWeek,
  });

  final List<WeekOfMonth> weekList;
  final WeekOfMonth selectedWeek;
  final void Function(WeekOfMonth week)? onSelectedWeek;

  @override
  Widget build(BuildContext context) {
    return Row(
      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children:
          weekList
              .mapIndexed(
                (index, item) => _WeekSegmentedItem(
                  week: item,
                  weekIndex: index,
                  isSelected: selectedWeek == item,
                  onTap: () => onSelectedWeek?.call(item),
                ),
              )
              .toList(),
    );
  }
}

class _WeekSegmentedItem extends StatelessWidget {
  const _WeekSegmentedItem({
    this.isSelected = false,
    required this.week,
    required this.weekIndex,
    this.onTap,
  });

  final bool isSelected;
  final WeekOfMonth week;
  final int weekIndex;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return CustomAnimatedPressableWidget(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.xSmallSpacing,
        ),
        child: Column(
          children: [
            CustomText(
              text: "${"week".tr()} ${weekIndex + 1}",
              textStyle: AppTextStyles.bodyLarge,
              color: AppColors.neutral6,
            ),
            AppSpacing.vertical(AppDimensions.xxSmallSpacing),
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border.all(
                  color: isSelected ? AppColors.appColor : colorScheme.outline,
                ),
                borderRadius: AppDimensions.smallBorderRadius,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.smallSpacing,
                vertical: AppDimensions.xxSmallSpacing,
              ),
              child: CustomText(
                text: "${week.start?.day} - ${week.end?.day}",
                color: isSelected ? colorScheme.onSurface : AppColors.neutral4,
                textStyle: AppTextStyles.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:oneship_mobile/core/base/base_import_components.dart';

class StatisticChartColumn extends StatefulWidget {
  const StatisticChartColumn({
    super.key,
    this.topLabel,
    required this.barHeight,
    required this.bottomAxisLabel,
    this.onTap,
  });

  final String? topLabel;
  final double barHeight;
  final String bottomAxisLabel;
  final Function(GlobalKey key)? onTap;

  @override
  State<StatisticChartColumn> createState() => _StatisticChartColumnState();
}

class _StatisticChartColumnState extends State<StatisticChartColumn> {
  final GlobalKey _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      key: _key,
      child: GestureDetector(
        onTap: () => widget.onTap?.call(_key),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // if (topLabel != null)
            //   Padding(
            //     padding: const EdgeInsets.only(
            //       bottom: AppDimensions.xxSmallSpacing,
            //     ),
            //     child: CustomText(
            //       text: topLabel!,
            //       textStyle: AppTextStyles.labelSmall,
            //       maxLine: 1,
            //     ),
            //   ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeInOut,
              height: widget.barHeight.clamp(2.0, double.infinity),
              decoration: BoxDecoration(
                color:
                    widget.barHeight == 0
                        ? AppColors.neutral7
                        : AppColors.appColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            CustomText(
              text: widget.bottomAxisLabel,
              textStyle: AppTextStyles.bodySmall,
              color: AppColors.neutral6,
            ),
          ],
        ),
      ),
    );
  }
}

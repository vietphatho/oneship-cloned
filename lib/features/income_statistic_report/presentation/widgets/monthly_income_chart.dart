import 'dart:math';

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_tooltip.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/monthly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_bloc.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/statistic_chart_column.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/weekly_income_chart.dart';

class MonthlyIncomeChart extends StatefulWidget {
  const MonthlyIncomeChart({super.key});

  @override
  State<MonthlyIncomeChart> createState() => _MonthlyIncomeChartState();
}

class _MonthlyIncomeChartState extends State<MonthlyIncomeChart> {
  final StatisticReportBloc _statisticReportBloc = getIt.get();
  final double _heighChartArea = 200;
  final double topLabelHeight = 28;
  final double bottomLabelHeight = 20.0;

  @override
  Widget build(BuildContext context) {
    final List<MonthlyStatisticsData> data =
        _statisticReportBloc.monthlyReport?.summary?.monthlyData ?? [];

    final int maxIncome =
        data.isEmpty
            ? 0
            : data.map((e) => e.income ?? 0).reduce((a, b) => max(a, b));

    return CustomCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.xSmallSpacing,
        vertical: AppDimensions.smallSpacing,
      ),
      child: SizedBox(
        height: _heighChartArea,
        child: Row(
          children: [
            // Padding(
            //   padding: EdgeInsets.only(
            //     top: topLabelHeight / 2,
            //     bottom: bottomLabelHeight,
            //   ),
            //   child: Column(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       CustomText(
            //         text: "+",
            //         textStyle: AppTextStyles.bodySmall,
            //         color: AppColors.neutral6,
            //       ),
            //       CustomText(
            //         text: "0",
            //         textStyle: AppTextStyles.bodySmall,
            //         color: AppColors.neutral6,
            //       ),
            //       CustomText(
            //         text: "0",
            //         textStyle: AppTextStyles.bodySmall,
            //         color: AppColors.neutral6,
            //       ),
            //     ],
            //   ),
            // ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (data.isEmpty) {
                    return const Center(child: CustomText(text: "-"));
                  }

                  // visual config
                  const double maxBarWidth = 40.0;
                  const double interItemSpacing = 4.0;

                  final double availableHeight = (constraints.maxHeight -
                          topLabelHeight -
                          bottomLabelHeight)
                      .clamp(20.0, double.infinity);

                  // compute bar width (do not let Expanded stretch full width)
                  final double totalSpacing =
                      (data.length - 1) * interItemSpacing;
                  final double computedWidth =
                      (constraints.maxWidth - totalSpacing) / data.length;
                  final double barWidth = min(maxBarWidth, computedWidth);

                  // if bars overflow horizontally, allow horizontal scroll
                  final double requiredWidth =
                      data.length * barWidth +
                      (data.length - 1) * interItemSpacing;
                  final Widget content = Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var e in data) ...[
                        StatisticChartColumn(
                          topLabel:
                              (e.income ?? 0) > 0
                                  ? (e.income ?? 0).toString()
                                  : null,
                          barHeight:
                              maxIncome > 0
                                  ? ((e.income ?? 0) / maxIncome) *
                                      availableHeight
                                  : 0.0,
                          bottomAxisLabel: "${e.month}",
                          onTap: (key) {
                            CustomTooltip.show(
                              context: context,
                              key: key,
                              child: StatisticsDataTooltip(
                                title: "${"month".tr()} ${e.month}",
                                data:
                                    "${"income".tr()}:"
                                    " ${StringUtils.formatShortCurrency(e.income ?? 0)}",
                              ),
                            );
                          },
                        ),
                        if (e != data.last)
                          const SizedBox(width: interItemSpacing),
                      ],
                    ],
                  );

                  return requiredWidth > constraints.maxWidth
                      ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: SizedBox(width: requiredWidth, child: content),
                      )
                      : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: content,
                      );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

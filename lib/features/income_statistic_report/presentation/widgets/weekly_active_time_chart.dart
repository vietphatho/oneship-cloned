// ...existing code...
import 'dart:math';

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_tooltip.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/weekly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_bloc.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/statistic_chart_column.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/weekly_income_chart.dart';
// ...existing code...

class WeeklyActiveTimeChart extends StatefulWidget {
  const WeeklyActiveTimeChart({super.key});

  @override
  State<WeeklyActiveTimeChart> createState() => _WeeklyActiveTimeChartState();
}

class _WeeklyActiveTimeChartState extends State<WeeklyActiveTimeChart> {
  final StatisticReportBloc _statisticReportBloc = getIt.get();
  final double _heighChartArea = 200;

  @override
  Widget build(BuildContext context) {
    final List<DailyStatisticsDataInWeek> data =
        _statisticReportBloc.weeklyReport?.summary?.dailyData ?? [];

    // use activeHours as the metric
    final double maxActiveHours =
        data.isEmpty
            ? 0
            : data.map((e) => e.activeHours ?? 0).reduce((a, b) => max(a, b));

    return CustomCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.xSmallSpacing,
        vertical: AppDimensions.smallSpacing,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(text: "active_time".tr()),
          AppSpacing.vertical(AppDimensions.smallSpacing),
          SizedBox(
            height: _heighChartArea,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (data.isEmpty) {
                  return const Center(child: CustomText(text: "-"));
                }

                // visual config
                const double maxBarWidth = 40.0;
                const double interItemSpacing = 12.0;
                const double topLabelHeight = 20.0;
                const double bottomLabelHeight = 20.0;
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
                            (e.activeHours ?? 0) > 0
                                ? (e.activeHours ?? 0).toString()
                                : null,
                        barHeight:
                            maxActiveHours > 0
                                ? ((e.activeHours ?? 0) / maxActiveHours) *
                                    availableHeight
                                : 0.0,
                        bottomAxisLabel: e.weekdayShortName,
                        onTap: (key) {
                          CustomTooltip.show(
                            context: context,
                            key: key,
                            child: StatisticsDataTooltip(
                              title: DateFormat(
                                Constant.defaultDateFormat,
                              ).format(e.date ?? DateTime.now()),
                              data:
                                  "${"active".tr()}:"
                                  " ${e.activeHours ?? 0} ${"hour".tr()}",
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
    );
  }
}

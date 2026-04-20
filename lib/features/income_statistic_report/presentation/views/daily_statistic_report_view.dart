import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/daily_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_bloc.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_state.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/statistic_report_daily_deliveried_orders_list_view.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/total_income_card.dart';

class DailyStatisticReportView extends StatefulWidget {
  const DailyStatisticReportView({super.key});

  @override
  State<DailyStatisticReportView> createState() =>
      _DailyStatisticReportViewState();
}

class _DailyStatisticReportViewState extends State<DailyStatisticReportView> {
  final StatisticReportBloc _statisticReportBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocBuilder(
      bloc: _statisticReportBloc,
      buildWhen: (_, state) => state is StatisticReportDailyFetchedState,
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.mediumSpacing,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                TotalIncomeCard(
                  amount:
                      _statisticReportBloc.dailyReport?.summary?.totalIncome ??
                      0,
                ),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                CustomText(
                  text: "active_time".tr(),
                  textStyle: AppTextStyles.bodyLarge,
                  color: colorScheme.onSurface,
                ),
                CustomText(
                  text:
                      _statisticReportBloc
                          .dailyReport
                          ?.summary
                          ?.activeTimeInText,
                  textStyle: AppTextStyles.titleLarge,
                  bold: true,
                  color: AppColors.appColor,
                ),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                CustomCard(
                  padding: AppDimensions.xxSmallPaddingAll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.smallSpacing,
                            ),
                            child: CustomText(
                              text:
                                  "${_statisticReportBloc.dailyReport?.summary?.totalOrders ?? 0}"
                                  " ${"deliveried_orders".tr()}",
                              textStyle: AppTextStyles.titleLarge,
                              color: colorScheme.onSurface,
                              bold: true,
                            ),
                          ),
                          IconButton(
                            onPressed: _onCalendarTapped,
                            icon: const Icon(
                              CupertinoIcons.calendar_today,
                              color: AppColors.neutral5,
                            ),
                          ),
                        ],
                      ),
                      // AppSpacing.vertical(AppDimensions.mediumSpacing),
                      const StatisticReportDailyDeliveriedOrdersListView(),
                    ],
                  ),
                ),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onCalendarTapped() {
    showDatePicker(
      context: context,
      firstDate: DateTimeUtils.minDate,
      lastDate: DateTime.now(),
      initialDate: _statisticReportBloc.dailyViewDate,
    ).then((date) {
      if (date != null) _statisticReportBloc.dailyViewDate = date;
    });
  }
}

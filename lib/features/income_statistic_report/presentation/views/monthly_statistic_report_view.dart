import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_bloc.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_state.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/monthly_active_time_chart.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/monthly_income_chart.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/statistic_report_year_picker.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/total_income_card.dart';

class MonthlyStatisticReportView extends StatefulWidget {
  const MonthlyStatisticReportView({super.key});

  @override
  State<MonthlyStatisticReportView> createState() =>
      _MonthlyStatisticReportViewState();
}

class _MonthlyStatisticReportViewState
    extends State<MonthlyStatisticReportView> {
  final StatisticReportBloc _statisticReportBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder(
      bloc: _statisticReportBloc,
      buildWhen: (_, state) => state is StatisticReportMonthlyFetchedState,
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
                StatisticReportYearPicker(
                  onYearChanged: (date) {
                    _statisticReportBloc.monthlyViewDate = date;
                  },
                ),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                TotalIncomeCard(
                  amount:
                      _statisticReportBloc
                          .monthlyReport
                          ?.summary
                          ?.totalIncome ??
                      0,
                ),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                MonthlyIncomeChart(),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                MonthlyActiveTimeChart(),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
              ],
            ),
          ),
        );
      },
    );
  }
}

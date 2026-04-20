import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/week_of_month.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_bloc.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_state.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/statistic_report_month_picker.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/statistic_report_week_picker.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/total_income_card.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/weekly_active_time_chart.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/weekly_income_chart.dart';

class WeeklyStatisticReportView extends StatefulWidget {
  const WeeklyStatisticReportView({super.key});

  @override
  State<WeeklyStatisticReportView> createState() =>
      _WeeklyStatisticReportViewState();
}

class _WeeklyStatisticReportViewState extends State<WeeklyStatisticReportView> {
  final StatisticReportBloc _statisticReportBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder(
      bloc: _statisticReportBloc,
      buildWhen: (_, state) => state is StatisticReportWeeklyFetchedState,
      builder: (context, state) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSpacing.vertical(AppDimensions.mediumSpacing),
              const _WeekPicker(),
              AppSpacing.vertical(AppDimensions.mediumSpacing),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.mediumSpacing,
                ),
                child: Column(
                  children: [
                    TotalIncomeCard(
                      amount:
                          _statisticReportBloc
                              .weeklyReport
                              ?.summary
                              ?.totalIncome ??
                          0,
                    ),
                    AppSpacing.vertical(AppDimensions.smallSpacing),
                    const WeeklyIncomeChart(),
                    AppSpacing.vertical(AppDimensions.smallSpacing),
                    const WeeklyActiveTimeChart(),
                    AppSpacing.vertical(AppDimensions.largeSpacing),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeekPicker extends StatefulWidget {
  const _WeekPicker();

  @override
  State<_WeekPicker> createState() => __WeekPickerState();
}

class __WeekPickerState extends State<_WeekPicker> {
  List<WeekOfMonth> _weekList = [];
  late DateTime _current;
  late WeekOfMonth _selectedWeek;

  final StatisticReportBloc _statisticReportBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _current = DateTime.now();
    _weekList = getWeeksInMonth(_current.month, _current.year);
    _selectedWeek = _weekList.first;
    _statisticReportBloc.selectedWeek = _selectedWeek;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.mediumSpacing,
          ),
          child: StatisticReportMonthPicker(
            initialDate: _current,
            onMonthChanged: (date) {
              setState(() {
                _weekList = getWeeksInMonth(date.month, date.year);
                _selectedWeek = _weekList.first;
                _statisticReportBloc.selectedWeek = _selectedWeek;
              });
            },
          ),
        ),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.smallSpacing,
          ),
          scrollDirection: Axis.horizontal,
          child: StatisticReportWeekPicker(
            weekList: _weekList,
            selectedWeek: _selectedWeek,
            onSelectedWeek: (week) {
              setState(() {
                _selectedWeek = week;
                _statisticReportBloc.selectedWeek = week;
              });
            },
          ),
        ),
      ],
    );
  }

  List<WeekOfMonth> getWeeksInMonth(int month, int year) {
    final firstDayOfMonth = DateTime(year, month, 1);
    final lastDayOfMonth = DateTime(year, month + 1, 0);

    final weeks = <WeekOfMonth>[];

    // Tuần hiện tại bắt đầu từ thứ Hai gần nhất (theo ISO)
    DateTime startOfWeek = firstDayOfMonth;
    if (startOfWeek.weekday != DateTime.monday) {
      startOfWeek = startOfWeek.subtract(
        Duration(days: startOfWeek.weekday - DateTime.monday),
      );
    }

    while (startOfWeek.isBefore(lastDayOfMonth) ||
        startOfWeek.isAtSameMomentAs(lastDayOfMonth)) {
      final endOfWeek = startOfWeek.add(const Duration(days: 6));
      final weekStart =
          startOfWeek.isBefore(firstDayOfMonth) ? firstDayOfMonth : startOfWeek;
      final weekEnd =
          endOfWeek.isAfter(lastDayOfMonth) ? lastDayOfMonth : endOfWeek;

      weeks.add(WeekOfMonth(start: weekStart, end: weekEnd));

      startOfWeek = startOfWeek.add(const Duration(days: 7));
    }

    return weeks;
  }
}

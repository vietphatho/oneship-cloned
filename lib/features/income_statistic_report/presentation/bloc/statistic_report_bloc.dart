import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/extensions/date_time_extension.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/daily_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/monthly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/weekly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/week_of_month.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/repository/statistic_report_repository.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_event.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_state.dart';

@lazySingleton
class StatisticReportBloc
    extends Bloc<StatisticReportEvent, StatisticReportState> {
  StatisticReportBloc(this._repository)
    : super(StatisticReportDailyFetchedState(Resource.loading())) {
    on<StatisticReportFetchDailyEvent>(_onDailyFetched);
    on<StatisticReportFetchWeeklyEvent>(_onWeeklyFetched);
    on<StatisticReportFetchMonthlyEvent>(_onMonthlyFetched);
  }

  final StatisticReportRepository _repository;

  DailyStatisticsReportResponse? _dailyReport;
  DailyStatisticsReportResponse? get dailyReport => _dailyReport;

  WeeklyStatisticsReportResponse? _weeklyReport;
  WeeklyStatisticsReportResponse? get weeklyReport => _weeklyReport;

  MonthlyStatisticsReportResponse? _monthlyReport;
  MonthlyStatisticsReportResponse? get monthlyReport => _monthlyReport;

  late WeekOfMonth _selectedWeek;
  set selectedWeek(WeekOfMonth week) {
    _selectedWeek = week;
    add(StatisticReportFetchWeeklyEvent(start: week.start!, end: week.end!));
  }

  DateTime _dailyViewDate = DateTime.now();
  DateTime get dailyViewDate => _dailyViewDate;
  set dailyViewDate(DateTime date) {
    _dailyViewDate = date;
    add(StatisticReportFetchDailyEvent(date));
  }

  DateTime _monthlyViewDate = DateTime(DateTime.now().year);
  DateTime get monthlyViewDate => _monthlyViewDate;
  set monthlyViewDate(DateTime date) {
    _monthlyViewDate = DateTime(date.year);
    add(StatisticReportFetchMonthlyEvent(date));
  }

  FutureOr<void> _onDailyFetched(
    StatisticReportFetchDailyEvent event,
    Emitter<StatisticReportState> emit,
  ) async {
    emit(StatisticReportDailyFetchedState(Resource.loading()));
    final response = await _repository.fetchDailyStatisticsReport(
      startDate: event.date.startOfDate,
      endDate: event.date.endOfDate,
    );
    _dailyReport = response.data;
    emit(StatisticReportDailyFetchedState(response));
  }

  FutureOr<void> _onWeeklyFetched(
    StatisticReportFetchWeeklyEvent event,
    Emitter<StatisticReportState> emit,
  ) async {
    emit(StatisticReportWeeklyFetchedState(Resource.loading()));
    final response = await _repository.fetchWeeklyStatisticsReport(
      startDate: event.start,
      endDate: event.end,
    );
    _weeklyReport = response.data;
    emit(StatisticReportWeeklyFetchedState(response));
  }

  FutureOr<void> _onMonthlyFetched(
    StatisticReportFetchMonthlyEvent event,
    Emitter<StatisticReportState> emit,
  ) async {
    emit(StatisticReportMonthlyFetchedState(Resource.loading()));
    final response = await _repository.fetchMonthlyStatisticsReport(
      startDate: DateTime(event.year.year, 1, 1),
      endDate: DateTime(event.year.year, 12, 31),
    );
    _monthlyReport = response.data;
    emit(StatisticReportMonthlyFetchedState(response));
  }

  void init() {
    add(StatisticReportFetchDailyEvent(_dailyViewDate));
    add(StatisticReportFetchMonthlyEvent(_monthlyViewDate));
  }
}

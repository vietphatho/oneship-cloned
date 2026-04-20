import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/daily_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/monthly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/weekly_statistics_report_response.dart';

abstract class StatisticReportState {
  const StatisticReportState();
}

class StatisticReportDailyFetchedState extends StatisticReportState {
  final Resource<DailyStatisticsReportResponse> resource;

  const StatisticReportDailyFetchedState(this.resource);
}

class StatisticReportWeeklyFetchedState extends StatisticReportState {
  final Resource<WeeklyStatisticsReportResponse> resource;

  const StatisticReportWeeklyFetchedState(this.resource);
}

class StatisticReportMonthlyFetchedState extends StatisticReportState {
  final Resource<MonthlyStatisticsReportResponse> resource;

  const StatisticReportMonthlyFetchedState(this.resource);
}

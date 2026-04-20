import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/daily_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/monthly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/weekly_statistics_report_response.dart';

abstract class StatisticReportRepository extends BaseRepository {
  Future<Resource<DailyStatisticsReportResponse>> fetchDailyStatisticsReport({
    int? page,
    int? limit,
    String? sortOrder,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<Resource<WeeklyStatisticsReportResponse>> fetchWeeklyStatisticsReport({
    int? page,
    int? limit,
    String? sortOrder,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<Resource<MonthlyStatisticsReportResponse>>
  fetchMonthlyStatisticsReport({
    int? page,
    int? limit,
    String? sortOrder,
    DateTime? startDate,
    DateTime? endDate,
  });
}

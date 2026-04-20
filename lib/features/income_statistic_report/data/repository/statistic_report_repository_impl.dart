import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/data_source/statistic_report_api.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/daily_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/monthly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/weekly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/repository/statistic_report_repository.dart';

@LazySingleton(as: StatisticReportRepository)
class StatisticReportRepositoryImpl extends StatisticReportRepository {
  final StatisticReportApi _api;
  String get _userId => getIt.get<UserManager>().currentUser?.id ?? "";

  static final DateFormat _dateFormat = DateFormat(Constant.requestDateFormat);

  StatisticReportRepositoryImpl(this._api);

  @override
  Future<Resource<DailyStatisticsReportResponse>> fetchDailyStatisticsReport({
    int? page,
    int? limit,
    String? sortOrder,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return request(
      () => _api.fetchDailyStatisticsReport(
        _userId,
        startDate: startDate != null ? _dateFormat.format(startDate) : null,
        endDate: endDate != null ? _dateFormat.format(endDate) : null,
        sortOrder: sortOrder,
        page: page,
        limit: limit,
      ),
    );
  }

  @override
  Future<Resource<MonthlyStatisticsReportResponse>>
  fetchMonthlyStatisticsReport({
    int? page,
    int? limit,
    String? sortOrder,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return request(
      () => _api.fetchMonthlyStatisticsReport(
        _userId,
        startDate: startDate != null ? _dateFormat.format(startDate) : null,
        endDate: endDate != null ? _dateFormat.format(endDate) : null,
        sortOrder: sortOrder,
        page: page,
        limit: limit,
      ),
    );
  }

  @override
  Future<Resource<WeeklyStatisticsReportResponse>> fetchWeeklyStatisticsReport({
    int? page,
    int? limit,
    String? sortOrder,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return request(
      () => _api.fetchWeeklyStatisticsReport(
        _userId,
        startDate: startDate != null ? _dateFormat.format(startDate) : null,
        endDate: endDate != null ? _dateFormat.format(endDate) : null,
        sortOrder: sortOrder,
        page: page,
        limit: limit,
      ),
    );
  }
}

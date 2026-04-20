import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/daily_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/monthly_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/weekly_statistics_report_response.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'statistic_report_api.g.dart';

@lazySingleton
@RestApi()
abstract class StatisticReportApi {
  @factoryMethod
  factory StatisticReportApi(Dio dio) = _StatisticReportApi;

  @GET("/api/v1/statistics/shipper/{shipperId}/earnings?periodType=day")
  Future<BaseResponse<DailyStatisticsReportResponse, BaseError>>
  fetchDailyStatisticsReport(
    @Path("shipperId") String shipperId, {
    @Query("page") int? page,
    @Query("limit") int? limit,
    @Query("sortOrder") String? sortOrder,
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });

  @GET("/api/v1/statistics/shipper/{shipperId}/earnings?periodType=week")
  Future<BaseResponse<WeeklyStatisticsReportResponse, BaseError>>
  fetchWeeklyStatisticsReport(
    @Path("shipperId") String shipperId, {
    @Query("page") int? page,
    @Query("limit") int? limit,
    @Query("sortOrder") String? sortOrder,
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });

  @GET("/api/v1/statistics/shipper/{shipperId}/earnings?periodType=year")
  Future<BaseResponse<MonthlyStatisticsReportResponse, BaseError>>
  fetchMonthlyStatisticsReport(
    @Path("shipperId") String shipperId, {
    @Query("page") int? page,
    @Query("limit") int? limit,
    @Query("sortOrder") String? sortOrder,
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });
}

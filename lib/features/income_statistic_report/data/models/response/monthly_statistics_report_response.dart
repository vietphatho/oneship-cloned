import 'package:freezed_annotation/freezed_annotation.dart';

part 'monthly_statistics_report_response.freezed.dart';
part 'monthly_statistics_report_response.g.dart';

@freezed
abstract class MonthlyStatisticsReportResponse
    with _$MonthlyStatisticsReportResponse {
  const factory MonthlyStatisticsReportResponse({
    @JsonKey(name: "summary") MonthlySummaryInfo? summary,
  }) = _MonthlyStatisticsReportResponse;

  factory MonthlyStatisticsReportResponse.fromJson(Map<String, dynamic> json) =>
      _$MonthlyStatisticsReportResponseFromJson(json);
}

@freezed
abstract class MonthlySummaryInfo with _$MonthlySummaryInfo {
  const factory MonthlySummaryInfo({
    @JsonKey(name: "year") int? year,
    @JsonKey(name: "totalIncome") int? totalIncome,
    @JsonKey(name: "totalActiveHours") double? totalActiveHours,
    @JsonKey(name: "monthlyData") List<MonthlyStatisticsData>? monthlyData,
  }) = _MonthlySummaryInfo;

  factory MonthlySummaryInfo.fromJson(Map<String, dynamic> json) =>
      _$MonthlySummaryInfoFromJson(json);
}

@freezed
abstract class MonthlyStatisticsData with _$MonthlyStatisticsData {
  const factory MonthlyStatisticsData({
    @JsonKey(name: "month") int? month,
    @JsonKey(name: "income") int? income,
    @JsonKey(name: "activeHours") double? activeHours,
  }) = _MonthlyStatisticsData;

  factory MonthlyStatisticsData.fromJson(Map<String, dynamic> json) =>
      _$MonthlyStatisticsDataFromJson(json);
}

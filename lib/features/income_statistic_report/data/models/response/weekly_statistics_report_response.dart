import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/routes/app_navigator.dart';

part 'weekly_statistics_report_response.freezed.dart';
part 'weekly_statistics_report_response.g.dart';

@freezed
abstract class WeeklyStatisticsReportResponse
    with _$WeeklyStatisticsReportResponse {
  const factory WeeklyStatisticsReportResponse({
    @JsonKey(name: "summary") WeeklySummaryInfo? summary,
  }) = _WeeklyStatisticsReportResponse;

  factory WeeklyStatisticsReportResponse.fromJson(Map<String, dynamic> json) =>
      _$WeeklyStatisticsReportResponseFromJson(json);
}

@freezed
abstract class WeeklySummaryInfo with _$WeeklySummaryInfo {
  const factory WeeklySummaryInfo({
    @JsonKey(name: "totalIncome") int? totalIncome,
    @JsonKey(name: "totalActiveHours") double? totalActiveHours,
    @JsonKey(name: "totalOrders") int? totalOrders,
    @JsonKey(name: "dailyData") List<DailyStatisticsDataInWeek>? dailyData,
  }) = _WeeklySummaryInfo;

  factory WeeklySummaryInfo.fromJson(Map<String, dynamic> json) =>
      _$WeeklySummaryInfoFromJson(json);
}

@freezed
abstract class DailyStatisticsDataInWeek with _$DailyStatisticsDataInWeek {
  const factory DailyStatisticsDataInWeek({
    @JsonKey(name: "date") DateTime? date,
    @JsonKey(name: "income") int? income,
    @JsonKey(name: "activeHours") double? activeHours,
    @JsonKey(name: "orderCount") int? orderCount,
  }) = _DailyStatisticsDataInWeek;

  factory DailyStatisticsDataInWeek.fromJson(Map<String, dynamic> json) =>
      _$DailyStatisticsDataInWeekFromJson(json);
}

extension DailyStatisticsDataInWeekExt on DailyStatisticsDataInWeek {
  String get weekdayShortName {
    if (date == null) return "--";
    final locale =
        Localizations.localeOf(AppNavigator.globalContext).toString();
    return DateFormat.E(locale).format(date!);
  }
}

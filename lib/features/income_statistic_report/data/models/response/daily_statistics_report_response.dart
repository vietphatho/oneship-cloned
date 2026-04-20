import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';

part 'daily_statistics_report_response.freezed.dart';
part 'daily_statistics_report_response.g.dart';

@freezed
abstract class DailyStatisticsReportResponse
    with _$DailyStatisticsReportResponse {
  const factory DailyStatisticsReportResponse({
    @JsonKey(name: "summary") DailySummaryInfo? summary,
    @JsonKey(name: "transactions") List<DailyTransactionInDay>? transactions,
    @JsonKey(name: "page") int? page,
    @JsonKey(name: "limit") int? limit,
    @JsonKey(name: "total") int? total,
    @JsonKey(name: "totalPages") int? totalPages,
  }) = _DailyStatisticsReportResponse;

  factory DailyStatisticsReportResponse.fromJson(Map<String, dynamic> json) =>
      _$DailyStatisticsReportResponseFromJson(json);
}

@freezed
abstract class DailySummaryInfo with _$DailySummaryInfo {
  const factory DailySummaryInfo({
    @JsonKey(name: "totalIncome") int? totalIncome,
    @JsonKey(name: "activeTime") double? activeTime,
    @JsonKey(name: "totalOrders") int? totalOrders,
  }) = _DailySummaryInfo;

  factory DailySummaryInfo.fromJson(Map<String, dynamic> json) =>
      _$DailySummaryInfoFromJson(json);
}

extension DailySummaryInfoExt on DailySummaryInfo {
  String get activeTimeInText {
    var dur = DateTimeUtils.durationFromHoursDouble(activeTime);
    final hours = dur.inHours;
    final minutes = dur.inMinutes % 60;
    if (dur == Duration.zero) {
      return "--";
    } else if (minutes == 0) {
      return "$hours ${"hour".tr()}";
    } else {
      return "$hours ${"hour".tr()} $minutes ${"minute".tr()}";
    }
  }
}

@freezed
abstract class DailyTransactionInDay with _$DailyTransactionInDay {
  const factory DailyTransactionInDay({
    @JsonKey(name: "trackingCode") String? trackingCode,
    @JsonKey(name: "status") String? status,
    @JsonKey(name: "amount") int? amount,
    @JsonKey(name: "completedAt") DateTime? completedAt,
  }) = _DailyTransactionInDay;

  factory DailyTransactionInDay.fromJson(Map<String, dynamic> json) =>
      _$DailyTransactionInDayFromJson(json);
}

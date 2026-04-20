import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/consts/income_statistic_report_enum.dart';

part 'chart_data_model.freezed.dart';
part 'chart_data_model.g.dart';

@freezed
abstract class ChartDataModel with _$ChartDataModel {
  const factory ChartDataModel({
    @JsonKey(name: "date") DateTime? date,
    @JsonKey(name: "income") int? income,
    @JsonKey(name: "active_dur") int? activeDur,
    @JsonKey(name: "type") StatisticReportType? type,
  }) = _ChartDataModel;

  factory ChartDataModel.fromJson(Map<String, dynamic> json) =>
      _$ChartDataModelFromJson(json);
}

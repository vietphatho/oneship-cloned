import 'package:freezed_annotation/freezed_annotation.dart';

part 'week_of_month.freezed.dart';
part 'week_of_month.g.dart';

@freezed
abstract class WeekOfMonth with _$WeekOfMonth {
  const factory WeekOfMonth({DateTime? start, DateTime? end}) = _WeekOfMonth;

  factory WeekOfMonth.fromJson(Map<String, dynamic> json) => _$WeekOfMonthFromJson(json);
}

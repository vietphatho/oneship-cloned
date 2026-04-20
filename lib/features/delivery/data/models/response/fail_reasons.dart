import 'package:freezed_annotation/freezed_annotation.dart';
part 'fail_reasons.freezed.dart';
part 'fail_reasons.g.dart';

@freezed
abstract class FailReasons with _$FailReasons {
  const factory FailReasons({
    String? id,
    String? code,
    String? name,
    String? description,
    bool? isActive,
    int? usedCount,
  }) = _FailReasons;

  factory FailReasons.fromJson(Map<String, Object?> json) =>
      _$FailReasonsFromJson(json);
}

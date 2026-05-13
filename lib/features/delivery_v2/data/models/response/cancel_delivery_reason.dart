import 'package:freezed_annotation/freezed_annotation.dart';

part 'cancel_delivery_reason.freezed.dart';
part 'cancel_delivery_reason.g.dart';

@freezed
abstract class CancelDeliveryReason with _$CancelDeliveryReason {
  const factory CancelDeliveryReason({
    String? id,
    String? code,
    String? name,
    String? description,
    bool? isActive,
    int? usedCount,
  }) = _CancelDeliveryReason;

  factory CancelDeliveryReason.fromJson(Map<String, Object?> json) =>
      _$CancelDeliveryReasonFromJson(json);
}

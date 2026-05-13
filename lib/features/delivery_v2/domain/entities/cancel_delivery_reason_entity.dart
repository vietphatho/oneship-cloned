import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/cancel_delivery_reason.dart';

part 'cancel_delivery_reason_entity.freezed.dart';

@freezed
abstract class CancelDeliveryReasonEntity with _$CancelDeliveryReasonEntity {
  const CancelDeliveryReasonEntity._();

  const factory CancelDeliveryReasonEntity({
    @Default("") String id,
    String? code,
    @Default("") String name,
    @Default("") String description,
    @Default(false) bool isActive,
    @Default(0) int usedCount,
  }) = _CancelDeliveryReasonEntity;

  factory CancelDeliveryReasonEntity.from(CancelDeliveryReason dto) {
    return CancelDeliveryReasonEntity(
      id: dto.id ?? "",
      code: dto.code,
      name: dto.name ?? "",
      description: dto.description ?? "",
      isActive: dto.isActive ?? false,
      usedCount: dto.usedCount ?? 0,
    );
  }

  CancelDeliveryReason toDto() {
    return CancelDeliveryReason(
      id: id,
      code: code,
      name: name,
      description: description,
      isActive: isActive,
      usedCount: usedCount,
    );
  }
}

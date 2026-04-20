import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';
import 'package:oneship_mobile/core/base/models/base_meta_response.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

part 'get_delivery_history_response.freezed.dart';
part 'get_delivery_history_response.g.dart';

@freezed
abstract class GetDeliveryHistoryResponse with _$GetDeliveryHistoryResponse {
  const factory GetDeliveryHistoryResponse({
    @JsonKey(name: "items") List<DeliveryHistoryRecord>? data,
    @JsonKey(name: "meta") BaseMetaResponse? meta,
  }) = _GetDeliveryHistoryResponse;

  factory GetDeliveryHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$GetDeliveryHistoryResponseFromJson(json);
}

@freezed
abstract class DeliveryHistoryRecord with _$DeliveryHistoryRecord {
  const factory DeliveryHistoryRecord({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "orderId") String? orderId,
    @JsonKey(name: "shipperId") String? shipperId,
    @JsonKey(name: "status") String? status,
    @JsonKey(name: "confirmationImages") List<String>? confirmationImages,
    @JsonKey(name: "notes") dynamic notes,
    @JsonKey(name: "recipientName") String? recipientName,
    @JsonKey(name: "recipientPhone") String? recipientPhone,
    @JsonKey(name: "coordinates") BaseCoordinates? coordinates,
    @JsonKey(name: "deliveredAt") DateTime? deliveredAt,
    @JsonKey(name: "failureReason") dynamic failureReason,
    @JsonKey(name: "codAmount") int? codAmount,
    @JsonKey(name: "collectAmount") int? collectAmount,
    @JsonKey(name: "shippingFee") int? shippingFee,
    @JsonKey(name: "isVerified") bool? isVerified,
    @JsonKey(name: "verifiedByUserId") dynamic verifiedByUserId,
    @JsonKey(name: "verifiedAt") dynamic verifiedAt,
    @JsonKey(name: "createdAt") DateTime? createdAt,
    @JsonKey(name: "updatedAt") DateTime? updatedAt,
    @JsonKey(name: "order") OrderDelivery? order,
    @JsonKey(name: "shipper") Shipper? shipper,
    @JsonKey(name: "verifiedBy") dynamic verifiedBy,
  }) = _DeliveryHistoryRecord;

  factory DeliveryHistoryRecord.fromJson(Map<String, dynamic> json) =>
      _$DeliveryHistoryRecordFromJson(json);
}

@freezed
abstract class OrderDelivery with _$OrderDelivery {
  const factory OrderDelivery({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "orderNumber") String? orderNumber,
    @JsonKey(name: "trackingCode") String? trackingCode,
    @JsonKey(name: "fullAddress") String? address,
  }) = _OrderDelivery;

  factory OrderDelivery.fromJson(Map<String, dynamic> json) =>
      _$OrderDeliveryFromJson(json);
}

extension DeliveryHistoryRecordExt on DeliveryHistoryRecord {
  OrderStatus get orderStatus =>
      OrderStatus.values.firstWhereOrNull((e) => e.enumFromServer == status) ??
      OrderStatus.unknown;
}

@freezed
abstract class Shipper with _$Shipper {
  const factory Shipper({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "displayName") String? displayName,
  }) = _Shipper;

  factory Shipper.fromJson(Map<String, dynamic> json) =>
      _$ShipperFromJson(json);
}

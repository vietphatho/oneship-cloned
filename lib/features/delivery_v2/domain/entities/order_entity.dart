import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

part 'order_entity.freezed.dart';
part 'order_entity.g.dart';

@freezed
abstract class OrderEntity with _$OrderEntity {
  const factory OrderEntity({
    String? trackingCode,
    @Default("") String orderId,
    @Default("") String packageId,

    String? status,
    String? lastDeliveryStatus,

    @Default("") String customerName,
    @Default("") String fullAddress,
    @Default("") String shopFullAddress,

    @Default(0) int collectAmount,
    @Default(false) bool hasCod,
    @Default("") String phone,
    @Default(0) int deliveryFee,

    @Default(true) bool isNew,

    CoordinatesEntity? coordinates,

    @Default(0) int sequenceInRoute,
    @Default(1) int dailySequence,

    @Default(0) int shippingFee,
  }) = _OrderEntity;

  factory OrderEntity.fromJson(Map<String, dynamic> json) =>
      _$OrderEntityFromJson(json);

  Map<String, dynamic> toJson();

  factory OrderEntity.fromDto(OrderModel dto) {
    return OrderEntity(
      trackingCode: dto.trackingCode,
      orderId: dto.orderId ?? "",
      packageId: dto.packageId ?? "",

      status: dto.status,
      lastDeliveryStatus: dto.lastDeliveryStatus,

      customerName: dto.customerName ?? "",

      fullAddress: dto.fullAddress ?? "",
      shopFullAddress: dto.shopFullAddress ?? "",

      collectAmount: dto.collectAmount ?? 0,
      hasCod: dto.hasCod ?? false,
      phone: dto.phone ?? "",
      deliveryFee: dto.deliveryFee ?? 0,

      isNew: dto.isNew,

      coordinates:
          dto.coordinates != null
              ? CoordinatesEntity.fromBase(dto.coordinates!)
              : null,

      sequenceInRoute: dto.sequenceInRoute,
      dailySequence: dto.dailySequence,

      shippingFee: dto.shippingFee ?? 0,
    );
  }
}

extension OrderEntityExt on OrderEntity {
  OrderStatus get orderStatus =>
      OrderStatus.values.firstWhereOrNull((e) => e.enumFromServer == status) ??
      OrderStatus.unknown;
}

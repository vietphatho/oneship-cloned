import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';
import 'package:oneship_mobile/core/base/models/base_meta_response.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

part 'get_orders_list_response.freezed.dart';
part 'get_orders_list_response.g.dart';

@freezed
abstract class GetOrdersListResponse with _$GetOrdersListResponse {
  const factory GetOrdersListResponse({
    @JsonKey(name: "items") List<OrderModel>? data,
    @JsonKey(name: "meta") BaseMetaResponse? meta,
  }) = _GetOrdersListResponse;

  factory GetOrdersListResponse.fromJson(Map<String, dynamic> json) =>
      _$GetOrdersListResponseFromJson(json);
}

@freezed
abstract class OrderModel with _$OrderModel {
  const factory OrderModel({
    String? trackingCode,
    String? orderId,
    String? packageId,
    String? status,
    String? customerName,
    String? fullAddress,
    int? collectAmount,
    bool? hasCod,
    String? phone,
    int? deliveryFee,
    @Default(true) bool isNew,
    BaseCoordinates? coordinates,
    int? sequenceInRoute,
    int? shippingFee,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);
}

extension OrderModelExt on OrderModel {
  OrderStatus get orderStatus =>
      OrderStatus.values.firstWhereOrNull((e) => e.enumFromServer == status) ??
      OrderStatus.unknown;
}

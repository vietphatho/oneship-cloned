import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

part 'delivery_history_filter_request.freezed.dart';
part 'delivery_history_filter_request.g.dart';

@freezed
abstract class DeliveryHistoryFilterRequest
    with _$DeliveryHistoryFilterRequest {
  const factory DeliveryHistoryFilterRequest({
    @JsonKey(name: "deliveryFrom") DateTime? deliveryFrom,
    @JsonKey(name: "deliveryTo") DateTime? deliveryTo,
    @JsonKey(name: "status") OrderStatus? status,
  }) = _DeliveryHistoryFilterRequest;

  factory DeliveryHistoryFilterRequest.fromJson(Map<String, dynamic> json) =>
      _$DeliveryHistoryFilterRequestFromJson(json);
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'shipper_general_information_response.freezed.dart';
part 'shipper_general_information_response.g.dart';

@freezed
abstract class ShipperGeneralInformationResponse
    with _$ShipperGeneralInformationResponse {
  const factory ShipperGeneralInformationResponse({
    @JsonKey(name: "userId") String? userId,
    @JsonKey(name: "totalOrders") int? totalOrders,
    @JsonKey(name: "totalActiveHours") double? totalActiveHours,
    @JsonKey(name: "totalShippingFee") int? totalShippingFee,
    @JsonKey(name: "totalShippingOrders") int? totalShippingOrders,
    @JsonKey(name: "totalDeliveredOrders") int? totalDeliveredOrders,
    @JsonKey(name: "totalReturnedOrders") int? totalReturnedOrders,
    @JsonKey(name: "totalCancelledOrders") int? totalCancelledOrders,
    @JsonKey(name: "totalDelayedOrders") int? totalDelayedOrders,
    @JsonKey(name: "balance") num? balance,
  }) = _ShipperGeneralInformationResponse;

  factory ShipperGeneralInformationResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$ShipperGeneralInformationResponseFromJson(json);
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'confirm_order_quantity_response.freezed.dart';
part 'confirm_order_quantity_response.g.dart';

@freezed
abstract class ConfirmOrderQuantityResponse
    with _$ConfirmOrderQuantityResponse {
  const factory ConfirmOrderQuantityResponse({
    @JsonKey(name: "packageId") String? packageId,
    @JsonKey(name: "confirmedAt") DateTime? confirmedAt,
    @JsonKey(name: "totalOrders") int? totalOrders,
    @JsonKey(name: "scannedOrders") int? scannedOrders,
  }) = _ConfirmOrderQuantityResponse;

  factory ConfirmOrderQuantityResponse.fromJson(Map<String, dynamic> json) =>
      _$ConfirmOrderQuantityResponseFromJson(json);
}

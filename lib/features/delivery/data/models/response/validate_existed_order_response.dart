import 'package:freezed_annotation/freezed_annotation.dart';

part 'validate_existed_order_response.freezed.dart';
part 'validate_existed_order_response.g.dart';

@freezed
abstract class ValidateExistedOrderResponse
    with _$ValidateExistedOrderResponse {
  const factory ValidateExistedOrderResponse({
    @JsonKey(name: "scanned") bool? scanned,
    @JsonKey(name: "orderId") String? orderId,
    @JsonKey(name: "packageId") String? packageId,
    @JsonKey(name: "scannedAt") DateTime? scannedAt,
    @JsonKey(name: "alreadyScanned") bool? alreadyScanned,
  }) = _ValidateExistedOrderResponse;

  factory ValidateExistedOrderResponse.fromJson(Map<String, dynamic> json) =>
      _$ValidateExistedOrderResponseFromJson(json);
}

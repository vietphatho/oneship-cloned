import 'package:freezed_annotation/freezed_annotation.dart';

part 'confirm_receive_orders_response.freezed.dart';
part 'confirm_receive_orders_response.g.dart';

@freezed
abstract class ConfirmReceiveOrdersResponse
    with _$ConfirmReceiveOrdersResponse {
  const factory ConfirmReceiveOrdersResponse({
    @JsonKey(name: "packageId") String? packageId,
    @JsonKey(name: "status") String? status,
    @JsonKey(name: "images") List<String>? images,
    @JsonKey(name: "confirmedAt") DateTime? confirmedAt,
  }) = _ConfirmReceiveOrdersResponse;

  factory ConfirmReceiveOrdersResponse.fromJson(Map<String, dynamic> json) =>
      _$ConfirmReceiveOrdersResponseFromJson(json);
}

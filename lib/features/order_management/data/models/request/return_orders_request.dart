import 'package:freezed_annotation/freezed_annotation.dart';

part 'return_orders_request.freezed.dart';
part 'return_orders_request.g.dart';

@freezed
abstract class ReturnOrdersRequest with _$ReturnOrdersRequest {
  const factory ReturnOrdersRequest({
    @JsonKey(name: "orderIds") List<String>? orderIds,
    @JsonKey(name: "hubId") String? hubId,
    @JsonKey(name: "latitude") double? latitude,
    @JsonKey(name: "longitude") double? longitude,
  }) = _ReturnOrdersRequest;

  factory ReturnOrdersRequest.fromJson(Map<String, dynamic> json) =>
      _$ReturnOrdersRequestFromJson(json);
}

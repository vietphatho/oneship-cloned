import 'package:freezed_annotation/freezed_annotation.dart';

part 'return_orders_response.freezed.dart';
part 'return_orders_response.g.dart';

@freezed
abstract class ReturnOrdersResponse with _$ReturnOrdersResponse {
  const factory ReturnOrdersResponse({
    @JsonKey(name: "savedCount") int? savedCount,
    @JsonKey(name: "savedOrderIds") List<String>? savedOrderIds,
    @JsonKey(name: "message") String? message,
  }) = _ReturnOrdersResponse;

  factory ReturnOrdersResponse.fromJson(Map<String, dynamic> json) =>
      _$ReturnOrdersResponseFromJson(json);
}

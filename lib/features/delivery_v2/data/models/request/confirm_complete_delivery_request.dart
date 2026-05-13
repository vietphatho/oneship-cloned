import 'package:freezed_annotation/freezed_annotation.dart';

part 'confirm_complete_delivery_request.freezed.dart';
part 'confirm_complete_delivery_request.g.dart';

@freezed
abstract class ConfirmCompleteDeliveryRequest
    with _$ConfirmCompleteDeliveryRequest {
  const factory ConfirmCompleteDeliveryRequest({
    String? packageId,
    String? orderId,
    String? status,
    String? failureReason,
    String? notes,
    String? recipientName,
    String? recipientPhone,
    String? deliveryAddress,
    double? latitude,
    double? longitude,
    @Default(0) int codAmount,
    @Default([]) List<String> files,
  }) = _ConfirmCompleteDeliveryRequest;

  factory ConfirmCompleteDeliveryRequest.fromJson(Map<String, dynamic> json) =>
      _$ConfirmCompleteDeliveryRequestFromJson(json);
}

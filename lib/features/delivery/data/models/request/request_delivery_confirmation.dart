import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_delivery_confirmation.freezed.dart';
part 'request_delivery_confirmation.g.dart';

@freezed
abstract class RequestDeliveryConfirmation with _$RequestDeliveryConfirmation {
  const factory RequestDeliveryConfirmation({
    @Default("") String orderId,
    @Default("") String status,
    String? notes,
    String? recipientName,
    String? recipientPhone,
    String? deliveryAddress,
    double? longitude,
    double? latitude,
    DateTime? deliveryTime,
    String? failureReason,
    double? codAmount,
    List<String>? files,
  }) = _RequestDeliveryConfirmation;

  factory RequestDeliveryConfirmation.fromJson(Map<String, dynamic> json) =>
      _$RequestDeliveryConfirmationFromJson(json);
}

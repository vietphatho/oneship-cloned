import 'package:freezed_annotation/freezed_annotation.dart';
part 'request_complete_delivery.freezed.dart';
part 'request_complete_delivery.g.dart';

@freezed
abstract class RequestCompleteDelivery with _$RequestCompleteDelivery {
  const factory RequestCompleteDelivery({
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
  }) = _RequestCompleteDelivery;

  factory RequestCompleteDelivery.fromJson(Map<String, dynamic> json) =>
      _$RequestCompleteDeliveryFromJson(json);
}

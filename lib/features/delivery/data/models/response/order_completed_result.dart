import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_completed_result.freezed.dart';
part 'order_completed_result.g.dart';

@freezed
abstract class OrderCompletedResult with _$OrderCompletedResult {
  const factory OrderCompletedResult({
    String? packageId,
    String? orderId,
    String? trackingCode,
    CustomerInfo? customerInfo,
    DateTime? arrivedAt,
    @Default(0) int sequenceInRoute,
  }) = _OrderCompletedResult;

  factory OrderCompletedResult.fromJson(Map<String, dynamic> json) =>
      _$OrderCompletedResultFromJson(json);
}

@freezed
abstract class CustomerInfo with _$CustomerInfo {
  const factory CustomerInfo({
    String? customerName,
    String? phone,
    String? fullAddress,
    int? wardCode,
    int? provinceCode,
    String? wardName,
    String? provinceName,
    int? shippingFee,
    int? codAmount,
    @Default(0) int totalAmount,
    @Default(0) int deliveryFee,
  }) = _CustomerInfo;

  factory CustomerInfo.fromJson(Map<String, dynamic> json) =>
      _$CustomerInfoFromJson(json);
}

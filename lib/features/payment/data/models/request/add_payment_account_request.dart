import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_payment_account_request.freezed.dart';
part 'add_payment_account_request.g.dart';

@freezed
abstract class AddPaymentAccountRequest with _$AddPaymentAccountRequest {
  const factory AddPaymentAccountRequest({
    @JsonKey(name: "cardHolderName") String? cardHolderName,
    @JsonKey(name: "cardNumber") String? cardNumber,
    @JsonKey(name: "bankName") String? bankName,
    @JsonKey(name: "expiryMonth") String? expiryMonth,
    @JsonKey(name: "expiryYear") String? expiryYear,
    @JsonKey(name: "isDefault") bool? isDefault,
    @JsonKey(name: "billingAddress") String? billingAddress,
    @JsonKey(name: "billingPostalCode") String? billingPostalCode,
  }) = _AddPaymentAccountRequest;

  factory AddPaymentAccountRequest.fromJson(Map<String, dynamic> json) =>
      _$AddPaymentAccountRequestFromJson(json);
}

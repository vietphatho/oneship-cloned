import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_linked_payment_accounts_response.freezed.dart';
part 'get_linked_payment_accounts_response.g.dart';

@freezed
abstract class GetLinkedPaymentAccountsResponse
    with _$GetLinkedPaymentAccountsResponse {
  const factory GetLinkedPaymentAccountsResponse({
    @JsonKey(name: "data") List<PaymentAccount>? data,
  }) = _GetLinkedPaymentAccountsResponse;

  factory GetLinkedPaymentAccountsResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$GetLinkedPaymentAccountsResponseFromJson(json);
}

@freezed
abstract class PaymentAccount with _$PaymentAccount {
  const factory PaymentAccount({
    @JsonKey(name: "id") dynamic id,
    @JsonKey(name: "cardHolderName") String? cardHolderName,
    @JsonKey(name: "accountName") String? accountName,
    @JsonKey(name: "maskedCardNumber") String? maskedCardNumber,
    @JsonKey(name: "bankNumber") String? bankNumber,
    @JsonKey(name: "cardBrand") String? cardBrand,
    @JsonKey(name: "bankName") String? bankName,
    @JsonKey(name: "bankShortName") String? bankShortName,
    @JsonKey(name: "bankCode") String? bankCode,
    @JsonKey(name: "isDefault") bool? isDefault,
    @JsonKey(name: "isActive") bool? isActive,
    @JsonKey(name: "isExpired") bool? isExpired,
    @JsonKey(name: "createdAt") DateTime? createdAt,
    String? logoUrl,
  }) = _PaymentAccount;

  factory PaymentAccount.fromJson(Map<String, dynamic> json) =>
      _$PaymentAccountFromJson(json);
}

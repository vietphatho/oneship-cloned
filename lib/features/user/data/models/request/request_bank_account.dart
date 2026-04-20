import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_bank_account.freezed.dart';
part 'request_bank_account.g.dart';

RequestBankAccount requestBankAccountFromJson(String str) =>
    RequestBankAccount.fromJson(json.decode(str));

String requestBankAccountToJson(RequestBankAccount data) => json.encode(data.toJson());

@freezed
abstract class RequestBankAccount with _$RequestBankAccount {
  const factory RequestBankAccount({
    String? cardHolderName,
    String? cardNumber,
    String? bankName,
    String? expiryMonth,
    String? expiryYear,
    @Default(true) bool isDefault,
    String? billingAddress,
    String? billingPostalCode,
  }) = _RequestBankAccount;

  factory RequestBankAccount.fromJson(Map<String, dynamic> json) =>
      _$RequestBankAccountFromJson(json);
}

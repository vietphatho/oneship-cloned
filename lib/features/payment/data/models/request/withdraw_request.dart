import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';

part 'withdraw_request.freezed.dart';
part 'withdraw_request.g.dart';

@freezed
abstract class WithdrawRequest with _$WithdrawRequest {
  const factory WithdrawRequest({
    @JsonKey(name: "ownerType") String? ownerType,
    @JsonKey(name: "amount") int? amount,
    @JsonKey(name: "currency") String? currency,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "paymentCardId") String? paymentCardId,
    @JsonKey(name: "secondPassword") String? secondPassword,
  }) = _WithdrawRequest;

  factory WithdrawRequest.fromJson(Map<String, dynamic> json) =>
      _$WithdrawRequestFromJson(json);

  factory WithdrawRequest.create({
    required int amount,
    String? description,
    required String paymentCardId,
    required String secondPassword,
  }) => WithdrawRequest(
    ownerType: OwnerType.SHIPPER,
    amount: amount,
    currency: Constant.currencyUnitRequest,
    description: description,
    paymentCardId: paymentCardId,
    secondPassword: secondPassword,
  );
}

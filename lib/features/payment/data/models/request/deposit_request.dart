import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/constants/constant.dart';

part 'deposit_request.freezed.dart';
part 'deposit_request.g.dart';

@freezed
abstract class DepositRequest with _$DepositRequest {
  const factory DepositRequest({
    @JsonKey(name: "ownerType") String? ownerType,
    @JsonKey(name: "amount") int? amount,
    @JsonKey(name: "currency") String? currency,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "paymentCardId") String? paymentCardId,
  }) = _DepositRequest;

  factory DepositRequest.fromJson(Map<String, dynamic> json) =>
      _$DepositRequestFromJson(json);

  factory DepositRequest.create({
    required String ownerType,
    required int amount,
    String? description,
    required String paymentCardId,
  }) => DepositRequest(
    ownerType: ownerType,
    amount: amount,
    currency: Constant.currencyUnitRequest,
    description: description,
    paymentCardId: paymentCardId,
  );
}

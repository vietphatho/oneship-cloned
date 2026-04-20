import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/payment/data/models/wallet.dart';

part 'withdraw_response.freezed.dart';
part 'withdraw_response.g.dart';

@freezed
abstract class WithdrawResponse with _$WithdrawResponse {
  const factory WithdrawResponse({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "walletId") String? walletId,
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "amount") int? amount,
    @JsonKey(name: "balanceBefore") int? balanceBefore,
    @JsonKey(name: "balanceAfter") int? balanceAfter,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "recipientAccount") int? recipientAccount,
    @JsonKey(name: "approvedBy") String? approvedBy,
    @JsonKey(name: "approvalNote") String? approvalNote,
    @JsonKey(name: "createdAt") DateTime? createdAt,
    @JsonKey(name: "wallet") Wallet? wallet,
  }) = _WithdrawResponse;

  factory WithdrawResponse.fromJson(Map<String, dynamic> json) =>
      _$WithdrawResponseFromJson(json);
}

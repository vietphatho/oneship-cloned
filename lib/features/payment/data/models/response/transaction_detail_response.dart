import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/data/models/wallet.dart';

part 'transaction_detail_response.freezed.dart';
part 'transaction_detail_response.g.dart';

@freezed
abstract class TransactionDetailResponse with _$TransactionDetailResponse {
  const factory TransactionDetailResponse({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "walletId") String? walletId,
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "amount") int? amount,
    @JsonKey(name: "balanceBefore") int? balanceBefore,
    @JsonKey(name: "balanceAfter") int? balanceAfter,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "paymentCardId") String? paymentCardId,
    @JsonKey(name: "approvedBy") String? approvedBy,
    @JsonKey(name: "approvalNote") String? approvalNote,
    @JsonKey(name: "createdAt") DateTime? createdAt,
    @JsonKey(name: "source") String? source,
    @JsonKey(name: "wallet") Wallet? wallet,
    @JsonKey(name: "paymentCard") PaymentAccount? paymentCard,
  }) = _TransactionDetailResponse;

  factory TransactionDetailResponse.fromJson(Map<String, dynamic> json) =>
      _$TransactionDetailResponseFromJson(json);
}

extension TransactionDetailResponseExt on TransactionDetailResponse {
  TransactionSource get enumTransactionSource =>
      TransactionSource.values.firstWhereOrNull((e) => e.beValue == source) ??
      TransactionSource.other;

  AmountDirection get transactionType =>
      AmountDirection.values.firstWhereOrNull((e) => e.type == type) ??
      AmountDirection.other;

  String get transactionBrief {
    if (type == AmountDirection.debit.typeName && paymentCard != null) {
      return "withdraw_transaction_des".tr(
        args: [(paymentCard?.maskedCardNumber ?? "")],
      );
    } else {
      return description ?? "unknown".tr();
    }
  }
}

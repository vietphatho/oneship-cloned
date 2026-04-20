import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/base_meta_response.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';

part 'transaction_history_response.freezed.dart';
part 'transaction_history_response.g.dart';

@freezed
abstract class TransactionHistoryResponse with _$TransactionHistoryResponse {
  const factory TransactionHistoryResponse({
    @JsonKey(name: "items") List<TransactionHistoryRecord>? data,
    @JsonKey(name: "meta") BaseMetaResponse? meta,
  }) = _TransactionHistoryResponse;

  factory TransactionHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$TransactionHistoryResponseFromJson(json);
}

@freezed
abstract class TransactionHistoryRecord with _$TransactionHistoryRecord {
  const factory TransactionHistoryRecord({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "walletId") String? walletId,
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "amount") int? amount,
    @JsonKey(name: "balanceBefore") int? balanceBefore,
    @JsonKey(name: "balanceAfter") int? balanceAfter,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "paymentCardId") String? paymentCardId,
    @JsonKey(name: "paymentCard") PaymentCardInfo? paymentCard,
    @JsonKey(name: "approvedBy") String? approvedBy,
    @JsonKey(name: "approvalNote") String? approvalNote,
    @JsonKey(name: "createdAt") DateTime? createdAt,
    @JsonKey(name: "source") String? source,
  }) = _TransactionHistoryRecord;

  factory TransactionHistoryRecord.fromJson(Map<String, dynamic> json) =>
      _$TransactionHistoryRecordFromJson(json);
}

extension TransactionHistoryRecordX on TransactionHistoryRecord {
  AmountDirection get amountDirection {
    return AmountDirection.values.firstWhereOrNull((e) => e.type == type) ??
        AmountDirection.other;
  }

  String get amountInText {
    var amountInCurrency = StringUtils.formatCurrency(amount ?? 0);
    if (amountDirection == AmountDirection.credit) {
      return "+ $amountInCurrency ${Constant.currencyUnit}";
    } else if (amountDirection == AmountDirection.debit) {
      return "- $amountInCurrency ${Constant.currencyUnit}";
    } else {
      return "--";
    }
  }

  String get balanceAfterInText {
    if (balanceAfter == null) return "--";
    return StringUtils.formatCurrency(balanceAfter!, withUnit: true);
  }

  String get transactionBrief {
    if (type == AmountDirection.debit.typeName && paymentCard != null) {
      return "withdraw_transaction_des".tr(
        args: ["***${paymentCard?.cardLastFour ?? ""}"],
      );
    } else {
      return description ?? "unknown".tr();
    }
  }

  TransactionType? get transactionType =>
      TransactionType.values.firstWhereOrNull((e) => e.requestName == type);
}

@freezed
abstract class PaymentCardInfo with _$PaymentCardInfo {
  const factory PaymentCardInfo({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "cardLastFour") String? cardLastFour,
  }) = _PaymentCardInfo;

  factory PaymentCardInfo.fromJson(Map<String, dynamic> json) =>
      _$PaymentCardInfoFromJson(json);
}

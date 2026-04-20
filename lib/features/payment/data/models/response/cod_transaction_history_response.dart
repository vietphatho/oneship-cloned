import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/base_meta_response.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';

part 'cod_transaction_history_response.freezed.dart';
part 'cod_transaction_history_response.g.dart';

@freezed
abstract class CodTransactionHistoryResponse
    with _$CodTransactionHistoryResponse {
  const factory CodTransactionHistoryResponse({
    @JsonKey(name: "items") List<CodTransactionHistory>? data,
    @JsonKey(name: "meta") BaseMetaResponse? meta,
  }) = _CodTransactionHistoryResponse;

  factory CodTransactionHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$CodTransactionHistoryResponseFromJson(json);
}

@freezed
abstract class CodTransactionHistory with _$CodTransactionHistory {
  const factory CodTransactionHistory({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "orderId") String? orderId,
    @JsonKey(name: "ownerId") String? ownerId,
    @JsonKey(name: "walletId") String? walletId,
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "codType") String? codType,
    @JsonKey(name: "amount") int? amount,
    @JsonKey(name: "balanceBefore") int? balanceBefore,
    @JsonKey(name: "balanceAfter") int? balanceAfter,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "status") String? status,
    @JsonKey(name: "settledAt") DateTime? settledAt,
    @JsonKey(name: "createdAt") DateTime? createdAt,
    @JsonKey(name: "updatedAt") DateTime? updatedAt,
  }) = _CodTransactionHistory;

  factory CodTransactionHistory.fromJson(Map<String, dynamic> json) =>
      _$CodTransactionHistoryFromJson(json);
}

extension CodTransactionHistoryExt on CodTransactionHistory {
  AmountDirection get enumType {
    return AmountDirection.values.firstWhereOrNull((e) => e.type == type) ??
        AmountDirection.other;
  }

  CodTransactionStatus get enumStatus {
    return CodTransactionStatus.values.firstWhereOrNull(
          (e) => e.requestValue == status,
        ) ??
        CodTransactionStatus.pending;
  }

  String get amountInText {
    var amountInCurrency = StringUtils.formatCurrency(amount ?? 0);
    if (enumType == AmountDirection.credit) {
      return "+ $amountInCurrency ${Constant.currencyUnit}";
    } else if (enumType == AmountDirection.debit) {
      return "- $amountInCurrency ${Constant.currencyUnit}";
    } else {
      return "--";
    }
  }
}

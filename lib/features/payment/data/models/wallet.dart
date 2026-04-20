import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';

part 'wallet.freezed.dart';
part 'wallet.g.dart';

@freezed
abstract class Wallet with _$Wallet {
  const factory Wallet({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "ownerType") String? ownerType,
    @JsonKey(name: "ownerId") String? ownerId,
    @JsonKey(name: "balance") int? balance,
    @JsonKey(name: "currency") String? currency,
    @JsonKey(name: "updatedAt") DateTime? updatedAt,
    @JsonKey(name: "createdAt") DateTime? createdAt,
    @JsonKey(name: "transactions") List<String>? transactions,
  }) = _Wallet;

  factory Wallet.fromJson(Map<String, dynamic> json) => _$WalletFromJson(json);
}

extension WalletExt on Wallet {
  CurrencyUnit get currencyUnit =>
      CurrencyUnit.values.firstWhereOrNull((e) => e.beValue == currency) ??
      CurrencyUnit.vnd;

  String get balanceWithUnit {
    if (balance == null) return "0 ${currencyUnit.unit.tr()}";
    return "${StringUtils.formatCurrency(balance!)} ${currencyUnit.unit.tr()}";
  }
}

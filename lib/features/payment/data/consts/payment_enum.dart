import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';

enum AmountDirection { credit, debit, other }

extension AmountDirectionExt on AmountDirection {
  static const _mapColor = {
    AmountDirection.credit: AppColors.moneyInColor,
    AmountDirection.debit: AppColors.moneyOutColor,
    AmountDirection.other: AppColors.neutral5,
  };

  static const _mapType = {
    AmountDirection.credit: "deposit",
    AmountDirection.debit: "withdraw",
    AmountDirection.other: "other",
  };

  static const _mapName = {
    AmountDirection.credit: "deposit",
    AmountDirection.debit: "withdraw",
    AmountDirection.other: "other",
  };

  Color get highlighColor => _mapColor[this]!;

  String get type => _mapType[this]!;

  String get typeName => _mapName[this]!;
}

enum PaymentMethod { bankTransfer, qr }

extension PaymentMethodExt on PaymentMethod {
  static const _mapName = {
    PaymentMethod.bankTransfer: "bank_transfer",
    PaymentMethod.qr: "payment_qr",
  };

  static const _mapIcon = {
    PaymentMethod.bankTransfer: "assets/icons/ic_transfer_money.svg",
    PaymentMethod.qr: "assets/icons/ic_payment_qr.svg",
  };

  String get name => _mapName[this]!;

  String get icon => _mapIcon[this]!;
}

enum TransactionType { deposit, withdraw, payment, refund, order }

extension TransactionTypeExt on TransactionType {
  static const _mapRequestName = {
    TransactionType.deposit: "deposit",
    TransactionType.withdraw: "withdraw",
    TransactionType.payment: "payment",
    TransactionType.refund: "refund",
    TransactionType.order: "order",
  };

  static const _mapTypeName = {
    TransactionType.deposit: "deposit",
    TransactionType.withdraw: "withdraw",
    TransactionType.payment: "payment",
    TransactionType.refund: "refund",
    TransactionType.order: "order",
  };

  static const _mapBgColor = {
    TransactionType.deposit: AppColors.moneyInColor,
    TransactionType.withdraw: AppColors.moneyOutColor,
    TransactionType.payment: AppColors.neutral5,
    TransactionType.refund: AppColors.neutral5,
    TransactionType.order: AppColors.neutral5,
  };

  static const _mapIcon = {
    TransactionType.deposit: "assets/icons/ic_deposit.svg",
    TransactionType.withdraw: "assets/icons/ic_wallet.svg",
    TransactionType.payment: "assets/icons/ic_wallet.svg",
    TransactionType.refund: "assets/icons/ic_wallet.svg",
    TransactionType.order: "assets/icons/ic_wallet.svg",
  };

  String get requestName => _mapRequestName[this]!;

  String get typeName => _mapTypeName[this]!;

  Color get backgroundColor => _mapBgColor[this]!;

  String get iconPath => _mapIcon[this]!;
}

class CodTransactionType {
  static const delivered = 'delivered';
  static const delayed = 'delayed';
  static const returned = 'returned';
}

enum CodTransactionStatus { pending, completed, failed, canceled }

extension CodTransactionStatusExt on CodTransactionStatus {
  static const _mapValue = {
    CodTransactionStatus.pending: 'pending',
    CodTransactionStatus.completed: 'completed',
    CodTransactionStatus.failed: 'failed',
    CodTransactionStatus.canceled: 'cancelled',
  };

  static const _mapColor = {
    CodTransactionStatus.pending: AppColors.warning,
    CodTransactionStatus.completed: AppColors.success,
    CodTransactionStatus.failed: AppColors.error,
    CodTransactionStatus.canceled: AppColors.error,
  };

  static const _mapIconPath = {
    CodTransactionStatus.pending: Icons.pending_actions_rounded,
    CodTransactionStatus.completed: Icons.check_rounded,
    CodTransactionStatus.failed: Icons.cancel_rounded,
    CodTransactionStatus.canceled: Icons.cancel_rounded,
  };

  String get requestValue => _mapValue[this]!;

  Color get color => _mapColor[this]!;

  Color get bgColor => color.withAlpha(30);

  IconData get icon => _mapIconPath[this]!;
}

enum TransactionSource {
  manual,
  system,
  bankTransfer,
  shippingFee,
  cod,
  orderPayment,
  refund,
  commission,
  bonus,
  penalty,
  other,
}

extension TransactionSourceExt on TransactionSource {
  static const _mapBeValue = {
    TransactionSource.manual: "manual",
    TransactionSource.system: "system",
    TransactionSource.bankTransfer: "bank_transfer",
    TransactionSource.shippingFee: "shipping_fee",
    TransactionSource.cod: "cod",
    TransactionSource.orderPayment: "order_payment",
    TransactionSource.refund: "refund",
    TransactionSource.commission: "commission",
    TransactionSource.bonus: "bonus",
    TransactionSource.penalty: "penalty",
    TransactionSource.other: "other",
  };

  static const _mapName = {
    TransactionSource.manual: "manual_transaction",
    TransactionSource.system: "system",
    TransactionSource.bankTransfer: "bank_transfer",
    TransactionSource.shippingFee: "shipping_fee",
    TransactionSource.cod: "cod",
    TransactionSource.orderPayment: "order_payment",
    TransactionSource.refund: "refund",
    TransactionSource.commission: "commission",
    TransactionSource.bonus: "bonus",
    TransactionSource.penalty: "penalty",
    TransactionSource.other: "other",
  };

  String get beValue => _mapBeValue[this]!;

  String get sourceName => _mapName[this]!;
}

enum CurrencyUnit { vnd, usd }

extension CurrencyUnitExt on CurrencyUnit {
  static const _mapBeValue = {CurrencyUnit.vnd: "vnd", CurrencyUnit.usd: "usd"};

  static const _mapName = {
    CurrencyUnit.vnd: Constant.currencyUnit,
    CurrencyUnit.usd: "USD",
  };

  String get beValue => _mapBeValue[this]!;

  String get unit => _mapName[this]!;
}

enum BankAccountType { company, personal }

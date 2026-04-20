import 'package:oneship_mobile/features/payment/data/models/request/deposit_request.dart';

abstract class DepositEvent {
  const DepositEvent();
}

class DepositDataChangeEvent extends DepositEvent {
  final String event;
  final dynamic data;

  DepositDataChangeEvent(this.event, [this.data]);

  static const String paymentAccountChanged = "payment_account_changed";
  static const String codAmountChanged = "cod_amount_changed";
  static const String codTransferContentChanged =
      "cod_transfer_content_changed";
}

class DepositGenerateQrCodeEvent extends DepositEvent {
  final num amount;
  final String note;

  const DepositGenerateQrCodeEvent({required this.amount, required this.note});
}

class DepositSubmitTransferInfoEvent extends DepositEvent {
  final DepositRequest request;

  const DepositSubmitTransferInfoEvent(this.request);
}

class DepositErrorEvent extends DepositEvent {
  final String message;

  const DepositErrorEvent(this.message);
}

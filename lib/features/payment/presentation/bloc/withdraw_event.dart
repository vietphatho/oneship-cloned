import 'package:oneship_mobile/features/payment/data/models/request/withdraw_request.dart';

abstract class WithdrawEvent {
  const WithdrawEvent();
}

class WithdrawDataChangeEvent extends WithdrawEvent {
  final String event;
  final dynamic data;

  static const String expWithdrawChanged = "exp_withdraw_changed";
  static const String paymentAccountChanged = "payment_account_changed";

  const WithdrawDataChangeEvent(this.event, [this.data]);
}

class WithdrawSubmitEvent extends WithdrawEvent {
  final WithdrawRequest request;

  const WithdrawSubmitEvent(this.request);
}

class WithdrawHistoryFetchingEvent extends WithdrawEvent {
  WithdrawHistoryFetchingEvent();
}

class WithdrawHistoryLoadMoreEvent extends WithdrawEvent {
  WithdrawHistoryLoadMoreEvent();
}

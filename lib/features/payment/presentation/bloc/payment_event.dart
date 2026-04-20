abstract class PaymentEvent {
  const PaymentEvent();
}

class PaymentInitEvent extends PaymentEvent {
  const PaymentInitEvent();
}

class PaymentLinkedAccountsFetchEvent extends PaymentEvent {
  const PaymentLinkedAccountsFetchEvent();
}

class PaymentCompanyBankAccountsFetchEvent extends PaymentEvent {
  const PaymentCompanyBankAccountsFetchEvent();
}

// class PaymentDataChangeEvent extends PaymentEvent {
//   final String event;
//   final dynamic data;

//   static const String expWithdrawChanged = "exp_withdraw_changed";

//   const PaymentDataChangeEvent(this.event, [this.data]);
// }

class PaymentSetDefaultPaymentMethodEvent extends PaymentEvent {
  final String paymentId;

  const PaymentSetDefaultPaymentMethodEvent(this.paymentId);
}

class PaymentGetTransactionHistoryEvent extends PaymentEvent {
  const PaymentGetTransactionHistoryEvent();
}

class PaymentLoadMoreTransactionHistoryEvent extends PaymentEvent {
  const PaymentLoadMoreTransactionHistoryEvent();
}

class PaymentGetCodTransactionHistoryEvent extends PaymentEvent {
  const PaymentGetCodTransactionHistoryEvent();
}

class PaymentLoadMoreCodTransactionHistoryEvent extends PaymentEvent {
  const PaymentLoadMoreCodTransactionHistoryEvent();
}

class PaymentFetchTransactionDetailEvent extends PaymentEvent {
  final String transactionId;

  const PaymentFetchTransactionDetailEvent(this.transactionId);
}

class PaymentFetchPrimaryAccountEvent extends PaymentEvent {
  const PaymentFetchPrimaryAccountEvent();
}

class PaymentFetchDepositAmountEvent extends PaymentEvent {
  const PaymentFetchDepositAmountEvent();
}

class PaymentFetchCODAmountEvent extends PaymentEvent {
  const PaymentFetchCODAmountEvent();
}

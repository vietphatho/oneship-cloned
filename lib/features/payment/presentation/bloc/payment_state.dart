import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/payment/data/models/response/cod_transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_detail_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/wallet.dart';

abstract class PaymentState {
  const PaymentState();
}

class PaymentInitState extends PaymentState {
  final Resource<Null> resource;

  const PaymentInitState(this.resource);
}

class PaymentLinkedAccountFetchedState extends PaymentState {
  final Resource<Null> resource;

  const PaymentLinkedAccountFetchedState(this.resource);
}

class PaymentCompanyBankAccountsAccountFetchedState extends PaymentState {
  final Resource<Null> resource;

  const PaymentCompanyBankAccountsAccountFetchedState(this.resource);
}

class PaymentSetDefaultPaymentMethodState extends PaymentState {
  final Resource<PaymentAccount> resource;

  const PaymentSetDefaultPaymentMethodState(this.resource);
}

// class PaymentDataChangedState extends PaymentState {
//   final String event;
//   final dynamic data;

//   const PaymentDataChangedState(this.event, [this.data]);
// }

class PaymentGetTransactionHistoryState extends PaymentState {
  final Resource<TransactionHistoryResponse> resource;

  PaymentGetTransactionHistoryState(this.resource);
}

class PaymentGetCodTransactionHistoryState extends PaymentState {
  final Resource<CodTransactionHistoryResponse> resource;

  PaymentGetCodTransactionHistoryState(this.resource);
}

class PaymentTransactionDetailFetchedState extends PaymentState {
  final Resource<TransactionDetailResponse> resource;

  PaymentTransactionDetailFetchedState(this.resource);
}

class PaymentPrimaryAccountFetchedState extends PaymentState {
  final Resource<Wallet> resource;

  PaymentPrimaryAccountFetchedState(this.resource);
}

class PaymentDepositAmountFetchedState extends PaymentState {
  final Resource<Wallet> resource;

  PaymentDepositAmountFetchedState(this.resource);
}

class PaymentCODAmountFetchedState extends PaymentState {
  final Resource<Wallet> resource;

  PaymentCODAmountFetchedState(this.resource);
}

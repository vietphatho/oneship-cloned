import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/withdraw_response.dart';

abstract class WithdrawState {
  const WithdrawState();
}

class WithdrawInitState extends WithdrawState {
  const WithdrawInitState();
}

class WithdrawDataChangedState extends WithdrawState {
  final String event;
  final dynamic data;

  const WithdrawDataChangedState(this.event, [this.data]);
}

class WithdrawSubmitedState extends WithdrawState {
  final Resource<WithdrawResponse> resource;

  WithdrawSubmitedState(this.resource);
}

class WithdrawHistoryFetchedState extends WithdrawState {
  final Resource<TransactionHistoryResponse> resource;

  WithdrawHistoryFetchedState(this.resource);
}

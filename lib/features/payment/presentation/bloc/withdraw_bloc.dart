import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/data/models/request/withdraw_request.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/repository/payment_repository.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_event.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_state.dart';

@lazySingleton
class WithdrawBloc extends Bloc<WithdrawEvent, WithdrawState> {
  WithdrawBloc(this._repository) : super(const WithdrawInitState()) {
    on<WithdrawDataChangeEvent>(_onDataChanged);
    on<WithdrawSubmitEvent>(_onWithdrawed);
    on<WithdrawHistoryFetchingEvent>(_onWithdrawHistoryFetched);
    on<WithdrawHistoryLoadMoreEvent>(_onWithdrawHistoryLoadMore);
  }

  final PaymentRepository _repository;

  TransactionHistoryResponse? _withdrawHistoryRes;
  int get _currentPage => _withdrawHistoryRes?.meta?.page ?? 1;
  bool get hasNoMoreData => _withdrawHistoryRes?.meta?.hasNext == false;

  List<TransactionHistoryRecord> _withdrawHistory = [];
  List<TransactionHistoryRecord> get withdrawHistory => _withdrawHistory;

  int _expWithdrawAmount = 0;
  int get expWithdrawAmount => _expWithdrawAmount;
  set expWithdrawAmount(int value) {
    _expWithdrawAmount = value;
    add(WithdrawDataChangeEvent(WithdrawDataChangeEvent.expWithdrawChanged, value));
  }

  PaymentAccount? _paymentMethod;
  PaymentAccount? get paymentMethod => _paymentMethod;
  set paymentMethod(PaymentAccount? value) {
    _paymentMethod = value;
    add(WithdrawDataChangeEvent(WithdrawDataChangeEvent.paymentAccountChanged, value));
  }

  String get expWithdrawAmountInText =>
      StringUtils.formatCurrency(_expWithdrawAmount, withUnit: true);

  FutureOr<void> _onDataChanged(
    WithdrawDataChangeEvent event,
    Emitter<WithdrawState> emit,
  ) {
    emit(WithdrawDataChangedState(event.event, event.data));
  }

  FutureOr<void> _onWithdrawed(
    WithdrawSubmitEvent event,
    Emitter<WithdrawState> emit,
  ) async {
    emit(WithdrawSubmitedState(Resource.loading()));
    final response = await _repository.withdraw(event.request);
    emit(WithdrawSubmitedState(response));
  }

  FutureOr<void> _onWithdrawHistoryFetched(
    WithdrawHistoryFetchingEvent event,
    Emitter<WithdrawState> emit,
  ) async {
    emit(WithdrawHistoryFetchedState(Resource.loading()));
    final res = await _repository.getTransactionHistory(
      transactionType: TransactionType.withdraw.requestName,
    );
    _withdrawHistoryRes = res.data;
    _withdrawHistory = res.data?.data ?? [];
    emit(WithdrawHistoryFetchedState(res));
  }

  FutureOr<void> _onWithdrawHistoryLoadMore(
    WithdrawHistoryLoadMoreEvent event,
    Emitter<WithdrawState> emit,
  ) async {
    emit(WithdrawHistoryFetchedState(Resource.loading()));
    final res = await _repository.getTransactionHistory(
      page: _currentPage + 1,
      transactionType: TransactionType.withdraw.requestName,
    );
    _withdrawHistoryRes = res.data;
    _withdrawHistory = [..._withdrawHistory, ...res.data?.data ?? []];
    emit(WithdrawHistoryFetchedState(res));
  }

  void withdraw(String secondPw) {
    WithdrawRequest request = WithdrawRequest.create(
      amount: _expWithdrawAmount,
      paymentCardId: _paymentMethod!.id!,
      secondPassword: secondPw,
    );
    add(WithdrawSubmitEvent(request));
  }

  void fetchWithdrawHistory() {
    add(WithdrawHistoryFetchingEvent());
  }

  void loadMoreWithdrawHistory() {
    add(WithdrawHistoryLoadMoreEvent());
  }
}

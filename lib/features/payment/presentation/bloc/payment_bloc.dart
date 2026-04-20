import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/features/auth/presentation/views/bank_data.dart';
import 'package:oneship_mobile/features/payment/data/models/response/cod_transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/vietnam_bank_model.dart';
import 'package:oneship_mobile/features/payment/data/models/wallet.dart';
import 'package:oneship_mobile/features/payment/data/repository/payment_repository.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_event.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_state.dart';

@lazySingleton
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc(this._repository) : super(PaymentInitState(Resource.loading())) {
    on<PaymentLinkedAccountsFetchEvent>(_onLinkedAccountFetched);
    on<PaymentCompanyBankAccountsFetchEvent>(_onCompanyBankAccountsFetched);
    on<PaymentSetDefaultPaymentMethodEvent>(_onSetPaymentMethodDefault);
    on<PaymentGetTransactionHistoryEvent>(_onGetTransactionHistory);
    on<PaymentLoadMoreTransactionHistoryEvent>(_onLoadMoreTransactionHistory);
    on<PaymentGetCodTransactionHistoryEvent>(_onGetCodTransactionHistory);
    on<PaymentLoadMoreCodTransactionHistoryEvent>(
      _onLoadMoreCodTransactionHistory,
    );
    on<PaymentFetchPrimaryAccountEvent>(_onPrimaryAccountFetched);
    on<PaymentFetchDepositAmountEvent>(_onDepositAmountFetched);
    on<PaymentFetchCODAmountEvent>(_onCODAmountFetched);
    on<PaymentFetchTransactionDetailEvent>(_onTransactionDetailFetched);
  }

  final PaymentRepository _repository;

  // Cache data
  List<PaymentAccount> _linkedPaymentAccount = [];
  List<PaymentAccount> get linkedPaymentAccount => _linkedPaymentAccount;

  List<PaymentAccount> _companyBankAccounts = [];
  List<PaymentAccount> get companyBankAccounts => _companyBankAccounts;

  final List<VietnamBankModel> _vietnamBanks = BankData.vietnamBanks;
  List<VietnamBankModel> get vietnamBanks => _vietnamBanks;

  PaymentAccount? _defaultPaymentMethod;
  PaymentAccount? get defaultPaymentMethod {
    if (_defaultPaymentMethod != null) return _defaultPaymentMethod;
    return _linkedPaymentAccount.firstWhereOrNull(
      (acc) => acc.isDefault == true,
    );
  }

  TransactionHistoryResponse? _transHistoryRes;
  int get _currentPage => _transHistoryRes?.meta?.page ?? 1;
  bool get hasNoMoreData => _transHistoryRes?.meta?.hasNext == false;

  List<TransactionHistoryRecord> _transactionHistory = [];
  List<TransactionHistoryRecord> get transactionHistory => _transactionHistory;

  CodTransactionHistoryResponse? _codTransHistoryRes;
  int get _codTransCurrentPage => _codTransHistoryRes?.meta?.page ?? 1;
  bool get codTransHasNoMoreData => _codTransHistoryRes?.meta?.hasNext == false;

  List<CodTransactionHistory> _codTransaction = [];
  List<CodTransactionHistory> get codTransaction => _codTransaction;

  Wallet? _primaryAccount;
  Wallet? get primaryAccount => _primaryAccount;
  String? get primaryBalance => _primaryAccount?.balanceWithUnit;

  Wallet? _depositAccount;
  Wallet? get depositAccount => _depositAccount;
  String? get depositBalance => _depositAccount?.balanceWithUnit;

  Wallet? _codAccount;
  Wallet? get codAccount => _codAccount;
  String? get codBalance => _codAccount?.balanceWithUnit;

  void _onLinkedAccountFetched(
    PaymentLinkedAccountsFetchEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentLinkedAccountFetchedState(Resource.loading()));

    final linkedPaymentAccRes = await _repository.getLinkedPaymentAccounts();
    _linkedPaymentAccount = linkedPaymentAccRes.data?.data ?? [];

    _linkedPaymentAccount =
        _linkedPaymentAccount.map((e) {
          var item = _vietnamBanks.firstWhereOrNull(
            (bank) => bank.shortName == e.bankName,
          );
          if (item != null) {
            return e.copyWith(logoUrl: item.logoUrl);
          }
          return e;
        }).toList();

    emit(PaymentLinkedAccountFetchedState(Resource.success(null)));
  }

  FutureOr<void> _onSetPaymentMethodDefault(
    PaymentSetDefaultPaymentMethodEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentSetDefaultPaymentMethodState(Resource.loading()));

    final response = await _repository.setDefaultPaymentMethod(
      paymentId: event.paymentId,
    );

    if (response.data != null) {
      _defaultPaymentMethod = response.data;
    }

    emit(PaymentSetDefaultPaymentMethodState(response));
  }

  FutureOr<void> _onGetTransactionHistory(
    PaymentGetTransactionHistoryEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentGetTransactionHistoryState(Resource.loading()));
    final response = await _repository.getTransactionHistory(
      page: 1,
      ownerType: [
        OwnerType.SHIPPER_COD,
        OwnerType.SHIPPER,
        OwnerType.SHIPPER_CONSIGNMENT,
      ],
    );
    _transHistoryRes = response.data;
    _transactionHistory = response.data?.data ?? [];
    emit(PaymentGetTransactionHistoryState(response));
  }

  FutureOr<void> _onLoadMoreTransactionHistory(
    PaymentLoadMoreTransactionHistoryEvent event,
    Emitter<PaymentState> emit,
  ) async {
    final res = await _repository.getTransactionHistory(
      page: _currentPage + 1,
      ownerType: [
        OwnerType.SHIPPER_COD,
        OwnerType.SHIPPER,
        OwnerType.SHIPPER_CONSIGNMENT,
      ],
    );
    if (res.state == Result.success) {
      _transHistoryRes = res.data;
      _transactionHistory = [..._transactionHistory, ...res.data?.data ?? []];
    }
    emit(PaymentGetTransactionHistoryState(res));
  }

  FutureOr<void> _onGetCodTransactionHistory(
    PaymentGetCodTransactionHistoryEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentGetCodTransactionHistoryState(Resource.loading()));
    final response = await _repository.getCodTransactionHistory(page: 1);
    _codTransHistoryRes = response.data;
    _codTransaction = response.data?.data ?? [];
    emit(PaymentGetCodTransactionHistoryState(response));
  }

  FutureOr<void> _onLoadMoreCodTransactionHistory(
    PaymentLoadMoreCodTransactionHistoryEvent event,
    Emitter<PaymentState> emit,
  ) async {
    final res = await _repository.getCodTransactionHistory(
      page: _currentPage + 1,
    );
    if (res.state == Result.success) {
      _codTransHistoryRes = res.data;
      _codTransaction = [..._codTransaction, ...res.data?.data ?? []];
    }
    emit(PaymentGetCodTransactionHistoryState(res));
  }

  FutureOr<void> _onPrimaryAccountFetched(
    PaymentFetchPrimaryAccountEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentPrimaryAccountFetchedState(Resource.loading()));
    final res = await _repository.fetchWalletInfo(OwnerType.SHIPPER);
    _primaryAccount = res.data;
    emit(PaymentPrimaryAccountFetchedState(res));
  }

  FutureOr<void> _onDepositAmountFetched(
    PaymentFetchDepositAmountEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentDepositAmountFetchedState(Resource.loading()));
    final res = await _repository.fetchWalletInfo(
      OwnerType.SHIPPER_CONSIGNMENT,
    );
    _depositAccount = res.data;
    emit(PaymentDepositAmountFetchedState(res));
  }

  FutureOr<void> _onCODAmountFetched(
    PaymentFetchCODAmountEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentCODAmountFetchedState(Resource.loading()));
    final res = await _repository.fetchWalletInfo(OwnerType.SHIPPER_COD);
    _codAccount = res.data;
    emit(PaymentCODAmountFetchedState(res));
  }

  FutureOr<void> _onTransactionDetailFetched(
    PaymentFetchTransactionDetailEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentTransactionDetailFetchedState(Resource.loading()));
    final res = await _repository.getTransactionDetail(event.transactionId);
    emit(PaymentTransactionDetailFetchedState(res));
  }

  FutureOr<void> _onCompanyBankAccountsFetched(
    PaymentCompanyBankAccountsFetchEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentCompanyBankAccountsAccountFetchedState(Resource.loading()));

    await _repository.getCompanyBankAccounts().then((companyBankAccRes) {
      _companyBankAccounts = companyBankAccRes.data ?? [];

      emit(
        PaymentCompanyBankAccountsAccountFetchedState(Resource.success(null)),
      );
    });
  }

  //

  void init() {
    refreshWallet();
    fetchLinkedAccounts();
    fetchCompanyBankAccounts();
  }

  void refreshWallet() {
    add(const PaymentFetchPrimaryAccountEvent());
    add(const PaymentFetchDepositAmountEvent());
    add(const PaymentFetchCODAmountEvent());
    fetchTransactionHistory();
    fetchCodTransactionHistory();
  }

  void refreshCODWallet() {
    add(const PaymentFetchCODAmountEvent());
    fetchTransactionHistory();
  }

  void setDefaultPayment(String paymentId) {
    add(PaymentSetDefaultPaymentMethodEvent(paymentId));
  }

  void fetchLinkedAccounts() {
    add(const PaymentLinkedAccountsFetchEvent());
  }

  void fetchCompanyBankAccounts() {
    add(const PaymentCompanyBankAccountsFetchEvent());
  }

  void fetchTransactionHistory() {
    add(const PaymentGetTransactionHistoryEvent());
  }

  void loadMoreTransactionHistory() {
    add(const PaymentLoadMoreTransactionHistoryEvent());
  }

  void fetchCodTransactionHistory() {
    add(const PaymentGetCodTransactionHistoryEvent());
  }

  void loadMoreCodTransactionHistory() {
    add(const PaymentLoadMoreCodTransactionHistoryEvent());
  }

  void fetchTransactionDetail(String transactionId) {
    add(PaymentFetchTransactionDetailEvent(transactionId));
  }
}

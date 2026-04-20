import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/payment/data/models/request/add_payment_account_request.dart';
import 'package:oneship_mobile/features/payment/data/repository/payment_repository.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/add_bank_account_event.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/add_bank_account_state.dart';

@LazySingleton()
class AddBankAccountBloc extends Bloc<AddBankAccountEvent, AddBankAccountState> {
  AddBankAccountBloc(this._repository) : super(const AddBankAccountInitState()) {
    on<AddBankAccountDataChangeEvent>(_onDataChanged);
    on<AddBankAccountSubmitEvent>(_onSubmited);
  }

  final PaymentRepository _repository;

  // data
  String _accountNumber = "";
  String _accountOwnerName = "";
  String _idCardNumber = "";
  String _phoneNumber = "";
  String _bankName = "";

  // getter & setter
  String get accountNumber => _accountNumber;
  set accountNumber(String value) {
    _accountNumber = value;
    add(AddBankAccountDataChangeEvent(value));
  }

  String get accountOwnerName => _accountOwnerName;
  set accountOwnerName(String value) {
    _accountOwnerName = value;
    add(AddBankAccountDataChangeEvent(value));
  }

  String get idCardNumber => _idCardNumber;
  set idCardNumber(String value) {
    _idCardNumber = value;
    add(AddBankAccountDataChangeEvent(value));
  }

  String get phoneNumber => _phoneNumber;
  set phoneNumber(String value) {
    _phoneNumber = value;
    add(AddBankAccountDataChangeEvent(value));
  }

  String get bankName => _bankName;
  set bankName(String value) {
    _bankName = value;
    add(AddBankAccountDataChangeEvent(value));
  }

  bool get isEnableSubmit =>
      _accountNumber.isNotEmpty &&
      _accountOwnerName.isNotEmpty &&
      _idCardNumber.isNotEmpty &&
      _bankName.isNotEmpty;

  void _onDataChanged(
    AddBankAccountDataChangeEvent event,
    Emitter<AddBankAccountState> emit,
  ) {
    emit(AddBankAccountDataChangedState(event.data));
  }

  void _onSubmited(
    AddBankAccountSubmitEvent event,
    Emitter<AddBankAccountState> emit,
  ) async {
    emit(AddBankAccountSubmitedState(Resource.loading()));

    final response = await _repository.addPaymentAccount(requestBody: event.request);

    emit(AddBankAccountSubmitedState(response));
  }

  void submit() {
    AddPaymentAccountRequest request = AddPaymentAccountRequest(
      cardHolderName: _accountOwnerName,
      cardNumber: _accountNumber,
      bankName: _bankName,
    );
    add(AddBankAccountSubmitEvent(request));
  }
}

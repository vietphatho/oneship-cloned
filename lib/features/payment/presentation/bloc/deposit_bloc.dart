import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/features/payment/data/models/request/deposit_request.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/data/repository/payment_repository.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_event.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_state.dart';

@lazySingleton
class DepositBloc extends Bloc<DepositEvent, DepositState> {
  DepositBloc(this._repository)
    : super(
        DepositDataChangedState(DepositDataChangeEvent.paymentAccountChanged),
      ) {
    on<DepositDataChangeEvent>(_onDataChanged);
    on<DepositGenerateQrCodeEvent>(_onCodDepositGenerateQr);
    on<DepositSubmitTransferInfoEvent>(_onSubmitTransferInfo);
    on<DepositErrorEvent>(_onError);
  }

  final PaymentRepository _repository;

  PaymentAccount? _paymentMethod;
  PaymentAccount? get paymentMethod => _paymentMethod;
  String? get _accountOwnerName =>
      _paymentMethod?.accountName ?? _paymentMethod?.cardHolderName;
  String? get _accountNumber =>
      _paymentMethod?.bankNumber ?? _paymentMethod?.maskedCardNumber;
  set paymentMethod(PaymentAccount? value) {
    _paymentMethod = value;
    add(
      DepositDataChangeEvent(
        DepositDataChangeEvent.paymentAccountChanged,
        value,
      ),
    );
  }

  int _depositAmount = 0;
  int get depositAmount => _depositAmount;
  set depositAmount(int value) {
    _depositAmount = value;
    add(DepositDataChangeEvent(DepositDataChangeEvent.codAmountChanged, value));
  }

  String _transferNote = "";
  String get transferNote => _transferNote;
  set transferNote(String value) {
    _transferNote = value;
    add(
      DepositDataChangeEvent(
        DepositDataChangeEvent.codTransferContentChanged,
        value,
      ),
    );
  }

  bool get canGenerateQr =>
      _accountNumber?.isNotEmpty == true &&
      _accountOwnerName?.isNotEmpty == true &&
      _depositAmount > 0 &&
      _transferNote.isNotEmpty;

  String _qrCodeUrl = "";
  String get qrCodeUrl => _qrCodeUrl;

  FutureOr<void> _onDataChanged(
    DepositDataChangeEvent event,
    Emitter<DepositState> emit,
  ) {
    emit(DepositDataChangedState(event.event, event.data));
  }

  FutureOr<void> _onCodDepositGenerateQr(
    DepositGenerateQrCodeEvent event,
    Emitter<DepositState> emit,
  ) {
    final accountNumber =
        _paymentMethod?.bankNumber ?? _paymentMethod?.maskedCardNumber;
    final bankShortName =
        _paymentMethod?.bankShortName ?? _paymentMethod?.bankName;
    String qrCodeUrl =
        "https://img.vietqr.io/image/"
        "$bankShortName-$accountNumber-qr_only.png"
        "?amount=$_depositAmount"
        "&addInfo=$_transferNote"
        "&accountName=$_accountOwnerName";
    _qrCodeUrl = qrCodeUrl;
    emit(DepositQrGeneratedState(qrCodeUrl));
  }

  FutureOr<void> _onSubmitTransferInfo(
    DepositSubmitTransferInfoEvent event,
    Emitter<DepositState> emit,
  ) async {
    emit(DepositTransferInfoSubmittedState(Resource.loading()));
    final response = await _repository.deposit(event.request);
    emit(DepositTransferInfoSubmittedState(response));
  }

  FutureOr<void> _onError(DepositErrorEvent event, Emitter<DepositState> emit) {
    emit(DepositErrorState(event.message));
  }

  //

  void generateQr({required num amount, required String note}) {
    add(DepositGenerateQrCodeEvent(amount: amount, note: note));
  }

  void submitCodTransferInfo() {
    DepositRequest request = DepositRequest.create(
      ownerType: OwnerType.SHIPPER_COD,
      amount: _depositAmount,
      paymentCardId: _paymentMethod!.id!.toString(),
      description: _transferNote,
    );
    add(DepositSubmitTransferInfoEvent(request));
  }

  void submitDepositTransferInfo() {
    DepositRequest request = DepositRequest.create(
      ownerType: OwnerType.SHIPPER_CONSIGNMENT,
      amount: _depositAmount,
      paymentCardId: _paymentMethod!.id!,
      description: _transferNote,
    );
    add(DepositSubmitTransferInfoEvent(request));
  }

  void error(String message) {
    add(DepositErrorEvent(message));
  }
}

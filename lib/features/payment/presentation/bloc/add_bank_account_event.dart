import 'package:oneship_mobile/features/payment/data/models/request/add_payment_account_request.dart';

abstract class AddBankAccountEvent {
  const AddBankAccountEvent();
}

class AddBankAccountDataChangeEvent extends AddBankAccountEvent {
  final dynamic data;

  const AddBankAccountDataChangeEvent(this.data);
}

class AddBankAccountSubmitEvent extends AddBankAccountEvent {
  final AddPaymentAccountRequest request;

  AddBankAccountSubmitEvent(this.request);
}

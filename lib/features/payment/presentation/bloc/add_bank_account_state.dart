import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';

abstract class AddBankAccountState {
  const AddBankAccountState();
}

class AddBankAccountInitState extends AddBankAccountState {
  const AddBankAccountInitState();
}

class AddBankAccountDataChangedState extends AddBankAccountState {
  final dynamic data;

  const AddBankAccountDataChangedState(this.data);
}

class AddBankAccountSubmitedState extends AddBankAccountState {
  final Resource<PaymentAccount> resource;

  AddBankAccountSubmitedState(this.resource);
}

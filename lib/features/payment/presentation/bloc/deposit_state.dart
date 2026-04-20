import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_detail_response.dart';

abstract class DepositState {
  const DepositState();
}

class DepositDataChangedState extends DepositState {
  final String event;
  final dynamic data;

  DepositDataChangedState(this.event, [this.data]);
}

class DepositQrGeneratedState extends DepositState {
  final String qrCodeUrl;

  DepositQrGeneratedState(this.qrCodeUrl);
}

class DepositTransferInfoSubmittedState extends DepositState {
  final Resource<TransactionDetailResponse> resource;

  const DepositTransferInfoSubmittedState(this.resource);
}

class DepositErrorState extends DepositState {
  final String message;

  const DepositErrorState(this.message);
}

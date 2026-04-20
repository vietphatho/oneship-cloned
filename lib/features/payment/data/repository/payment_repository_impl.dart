import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/data/data_sources/payment_api.dart';
import 'package:oneship_mobile/features/payment/data/models/request/add_payment_account_request.dart';
import 'package:oneship_mobile/features/payment/data/models/request/deposit_request.dart';
import 'package:oneship_mobile/features/payment/data/models/request/withdraw_request.dart';
import 'package:oneship_mobile/features/payment/data/models/response/cod_transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_detail_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/withdraw_response.dart';
import 'package:oneship_mobile/features/payment/data/models/wallet.dart';
import 'package:oneship_mobile/features/payment/data/repository/payment_repository.dart';

@LazySingleton(as: PaymentRepository)
class PaymentRepositoryImpl extends PaymentRepository {
  final PaymentApi _api;
  String get _userId => getIt.get<UserManager>().currentUser?.id ?? "";

  PaymentRepositoryImpl(this._api);

  @override
  Future<Resource<PaymentAccount>> addPaymentAccount({
    required AddPaymentAccountRequest requestBody,
  }) {
    return request(
      () => _api.addPaymentAccount(userId: _userId, request: requestBody),
    );
  }

  @override
  Future<Resource<GetLinkedPaymentAccountsResponse>>
  getLinkedPaymentAccounts() {
    return request(() => _api.getLinkedPaymentAccounts(userId: _userId));
  }

  @override
  Future<Resource<List<PaymentAccount>>> getCompanyBankAccounts() {
    return request(() => _api.getCompanyBankAccounts());
  }

  @override
  Future<Resource<PaymentAccount>> setDefaultPaymentMethod({
    required String paymentId,
  }) {
    return request(
      () => _api.setDefaultPaymentMethod(userId: _userId, paymentId: paymentId),
    );
  }

  @override
  Future<Resource<WithdrawResponse>> withdraw(WithdrawRequest requestBody) {
    return request(() => _api.withdraw(requestBody: requestBody));
  }

  @override
  Future<Resource<TransactionDetailResponse>> deposit(
    DepositRequest requestBody,
  ) {
    return request(() => _api.deposit(request: requestBody));
  }

  @override
  Future<Resource<TransactionHistoryResponse>> getTransactionHistory({
    int? page,
    int? limit,
    String? sortOrder,
    String? transactionType,
    List<String>? ownerType,
  }) {
    return request(
      () => _api.getTransactionHistory(
        ownerId: _userId,
        page: page,
        limit: limit,
        sortOrder: sortOrder,
        transactionType: transactionType,
        ownerType: ownerType,
      ),
    );
  }

  @override
  Future<Resource<Wallet>> fetchWalletInfo(String ownerType) {
    return request(
      () => _api.fetchWalletInfo(ownerId: _userId, ownerType: ownerType),
    );
  }

  @override
  Future<Resource<CodTransactionHistoryResponse>> getCodTransactionHistory({
    int? page,
    int? limit,
    String? sortOrder,
    String? codType,
    String? status,
  }) {
    return request(
      () => _api.getCodTransactionHistory(
        ownerId: _userId,
        page: page,
        limit: limit,
        sortOrder: sortOrder,
        codType: codType,
        status: status,
      ),
    );
  }

  @override
  Future<Resource<TransactionDetailResponse>> getTransactionDetail(
    String transactionId,
  ) {
    return request(() => _api.getTransactionDetail(transactionId));
  }
}

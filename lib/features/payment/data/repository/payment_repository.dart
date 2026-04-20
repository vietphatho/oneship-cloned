import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/payment/data/models/request/add_payment_account_request.dart';
import 'package:oneship_mobile/features/payment/data/models/request/deposit_request.dart';
import 'package:oneship_mobile/features/payment/data/models/request/withdraw_request.dart';
import 'package:oneship_mobile/features/payment/data/models/response/cod_transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_detail_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/withdraw_response.dart';
import 'package:oneship_mobile/features/payment/data/models/wallet.dart';

abstract class PaymentRepository extends BaseRepository {
  Future<Resource<GetLinkedPaymentAccountsResponse>> getLinkedPaymentAccounts();

  Future<Resource<List<PaymentAccount>>> getCompanyBankAccounts();

  Future<Resource<PaymentAccount>> addPaymentAccount({
    required AddPaymentAccountRequest requestBody,
  });

  Future<Resource<PaymentAccount>> setDefaultPaymentMethod({
    required String paymentId,
  });

  Future<Resource<WithdrawResponse>> withdraw(WithdrawRequest requestBody);

  Future<Resource<TransactionDetailResponse>> deposit(
    DepositRequest requestBody,
  );

  Future<Resource<TransactionHistoryResponse>> getTransactionHistory({
    int? page,
    int? limit,
    String? sortOrder,
    String? transactionType,
    List<String>? ownerType,
  });

  Future<Resource<CodTransactionHistoryResponse>> getCodTransactionHistory({
    int? page,
    int? limit,
    String? sortOrder,
    String? codType,
    String? status,
  });

  Future<Resource<TransactionDetailResponse>> getTransactionDetail(
    String transactionId,
  );

  Future<Resource<Wallet>> fetchWalletInfo(String ownerType);
}

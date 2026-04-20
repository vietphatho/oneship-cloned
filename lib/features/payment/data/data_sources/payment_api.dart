import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/payment/data/models/request/add_payment_account_request.dart';
import 'package:oneship_mobile/features/payment/data/models/request/deposit_request.dart';
import 'package:oneship_mobile/features/payment/data/models/request/withdraw_request.dart';
import 'package:oneship_mobile/features/payment/data/models/response/cod_transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_detail_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/data/models/response/withdraw_response.dart';
import 'package:oneship_mobile/features/payment/data/models/wallet.dart';
import 'package:retrofit/retrofit.dart';

part 'payment_api.g.dart';

@lazySingleton
@RestApi()
abstract class PaymentApi {
  @factoryMethod
  factory PaymentApi(Dio dio) = _PaymentApi;

  @GET("/api/v1/users/{id}/payment-cards")
  Future<BaseResponse<GetLinkedPaymentAccountsResponse, BaseError>>
  getLinkedPaymentAccounts({@Path("id") required String userId});

  @GET("/api/v1/wallets/bank-accounts")
  Future<BaseResponse<List<PaymentAccount>, BaseError>>
  getCompanyBankAccounts();

  @POST("/api/v1/users/{id}/payment-cards")
  Future<BaseResponse<PaymentAccount, BaseError>> addPaymentAccount({
    @Path("id") required String userId,
    @Body() required AddPaymentAccountRequest request,
  });

  @PATCH("/api/v1/users/{id}/payment-cards/{cardId}/set-default")
  Future<BaseResponse<PaymentAccount, BaseError>> setDefaultPaymentMethod({
    @Path("id") required String userId,
    @Path("cardId") required String paymentId,
  });

  @POST("/api/v1/wallets/withdraw")
  Future<BaseResponse<WithdrawResponse, BaseError>> withdraw({
    @Body() required WithdrawRequest requestBody,
  });

  @POST("/api/v1/wallets/deposit")
  Future<BaseResponse<TransactionDetailResponse, BaseError>> deposit({
    @Body() required DepositRequest request,
  });

  @GET("/api/v1/wallets/{ownerId}/transactions")
  Future<BaseResponse<TransactionHistoryResponse, BaseError>>
  getTransactionHistory({
    @Path("ownerId") required String ownerId,
    @Query("ownerType") List<String>? ownerType,
    @Query("page") int? page,
    @Query("limit") int? limit,
    @Query("sortOrder") String? sortOrder,
    @Query("transactionType") String? transactionType,
  });

  @GET("/api/v1/wallets/{ownerId}/cod-transactions")
  Future<BaseResponse<CodTransactionHistoryResponse, BaseError>>
  getCodTransactionHistory({
    @Path("ownerId") required String ownerId,
    @Query("codType") String? codType,
    @Query("status") String? status,
    @Query("page") int? page,
    @Query("limit") int? limit,
    @Query("sortOrder") String? sortOrder,
  });

  @GET("/api/v1/wallets/transactions/{id}")
  Future<BaseResponse<TransactionDetailResponse, BaseError>>
  getTransactionDetail(@Path("id") String transactionId);

  @GET("/api/v1/wallets/{owner_id}/type/{ownerType}")
  Future<BaseResponse<Wallet, BaseError>> fetchWalletInfo({
    @Path("owner_id") required String ownerId,
    @Path("ownerType") required String ownerType,
  });
}

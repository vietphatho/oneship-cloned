import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/auth/data/models/request/login_request.dart';
import 'package:oneship_mobile/features/auth/data/models/request/request_register_account.dart';
import 'package:oneship_mobile/features/auth/data/models/request/update_fcm_token_request.dart';
import 'package:oneship_mobile/features/auth/data/models/response/login_error_response.dart';
import 'package:oneship_mobile/features/auth/data/models/response/login_response.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:retrofit/retrofit.dart';

part 'auth_api.g.dart';

// run build runner to gen code

@lazySingleton
@RestApi()
abstract class AuthApi {
  @factoryMethod
  factory AuthApi(Dio dio) = _AuthApi;
  //login
  @POST("/api/v1/auth/login")
  Future<BaseResponse<LoginResponse, LoginErrorResponse>> login(
    @Body() LoginRequest body,
  );

  @POST("/api/v1/auth/logout-session")
  Future<BaseResponse<dynamic, BaseError>> logout();

  //register account
  @POST("/api/v1/users")
  Future<BaseResponse<dynamic, BaseError>> registerAccount(
    @Body() RequestRegisterAccount body,
  );

  //gen otp code
  @POST("/api/v1/auth/shipper/register-otp")
  Future<BaseResponse<OtpResult, OtpError>> genOtpCode(
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/v1/fcm-token")
  Future<BaseResponse> updateFcmToken(
    @Body() UpdateFcmTokenRequest requestBody,
  );
}

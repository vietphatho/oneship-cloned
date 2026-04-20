import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:retrofit/retrofit.dart';

part 'forgot_password_api.g.dart';
// run build runner to gen code

@lazySingleton
@RestApi()
abstract class ForgotPasswordApi {
  @factoryMethod
  factory ForgotPasswordApi(Dio dio) = _ForgotPasswordApi;

  @POST("/api/v1/shippers/password/forgot")
  Future<BaseResponse<dynamic, OtpError>> requestOtpForgotPwd(
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/v1/shippers/password/verify-otp")
  Future<BaseResponse<dynamic, BaseError>> verifyOtpForgotPwd(
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/v1/shippers/password/reset")
  Future<BaseResponse<dynamic, BaseError>> resetPassword(
    @Body() Map<String, dynamic> body,
  );
}

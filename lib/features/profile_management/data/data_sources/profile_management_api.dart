import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/create_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/get_otp_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/verify_otp_request.dart';
import 'package:retrofit/retrofit.dart';

part 'profile_management_api.g.dart';

@lazySingleton
@RestApi()
abstract class ProfileManagementApi {
  @factoryMethod
  factory ProfileManagementApi(Dio dio) = _ProfileManagementApi;

  @POST("/api/v1/users/second-password/request-otp")
  Future<BaseResponse<OtpResult, OtpError>> genOtpCode(
    @Body() GetOtpRequest body,
  );

  @POST("/api/v1/users/second-password/verify-otp")
  Future<BaseResponse<BaseError, BaseError>> verifyOtp(
    @Body() VerifyOtpRequest body,
  );

  @POST("/api/v1/users/second-password/create-with-otp")
  Future<BaseResponse<BaseError, BaseError>> createSecondPassword(
    @Body() CreateSecondPasswordRequest body,
  );

  @POST("/api/v1/users/second-password/change/request-otp")
  Future<BaseResponse<OtpResult, OtpError>> sendOtpChangeSecondPw(
    @Body() GetOtpRequest body,
  );

  @POST("/api/v1/users/second-password/change/verify-otp")
  Future<BaseResponse<BaseError, BaseError>> verifyOtpChangeSecondPw(
    @Body() VerifyOtpRequest body,
  );

  @POST("/api/v1/users/second-password/create-with-otp")
  Future<BaseResponse<BaseError, BaseError>> changeSecondPassword(
    @Body() ChangeSecondPasswordRequest body,
  );

  @PATCH("/api/v1/users/password")
  Future<BaseResponse<BaseError, BaseError>> changePassword(
    @Body() ChangePasswordRequest body,
  );
}

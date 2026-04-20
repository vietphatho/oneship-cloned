import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_reset_password.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_verify_otp.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/forgot_password/data/data_source/forgot_password_api.dart';
import 'package:oneship_mobile/features/forgot_password/data/repository/forgot_password_repository.dart';

@LazySingleton(as: ForgotPasswordRepository)
class ForgotPasswordRepositoryImpl extends ForgotPasswordRepository {
  final ForgotPasswordApi _api;

  ForgotPasswordRepositoryImpl(this._api);
  @override
  Future<Resource> requestOtpForgotPwd(String phone) async {
    return request<dynamic, OtpError>(
      () => _api.requestOtpForgotPwd({"phone": phone}),
      errorParsing: (errorJson) => OtpError.fromJson(errorJson),
    );
  }

  @override
  Future<Resource> resetPassword(RequestResetPassword requestReset) async {
    return request<dynamic, dynamic>(
      () => _api.resetPassword(requestReset.toJson()),
    );
  }

  @override
  Future<Resource> verifyOtpForgotPwd(RequestVerifyOtp requestVerify) async {
    return request<dynamic, dynamic>(
      () => _api.verifyOtpForgotPwd(requestVerify.toJson()),
    );
  }
}

import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_reset_password.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_verify_otp.dart';

abstract class ForgotPasswordRepository extends BaseRepository {
  Future<Resource> requestOtpForgotPwd(String phone);

  Future<Resource> verifyOtpForgotPwd(RequestVerifyOtp requestVerify);

  Future<Resource> resetPassword(RequestResetPassword requestReset);
}

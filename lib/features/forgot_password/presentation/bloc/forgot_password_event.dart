import 'package:oneship_mobile/features/forgot_password/data/models/request/request_reset_password.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_verify_otp.dart';

abstract class ForgotPasswordEvent {
  const ForgotPasswordEvent();
}

class RequestOtpForgotPwdEvent extends ForgotPasswordEvent {
  final String phoneNumber;

  RequestOtpForgotPwdEvent(this.phoneNumber);
}

class VerifyOtpForgotPwdEvent extends ForgotPasswordEvent {
  final RequestVerifyOtp requestVerifyOtp;

  VerifyOtpForgotPwdEvent(this.requestVerifyOtp);
}

class ResetPasswordEvent extends ForgotPasswordEvent {
  final RequestResetPassword requestResetPassword;

  ResetPasswordEvent(this.requestResetPassword);
}

class SetCurrentPage extends ForgotPasswordEvent {
  final int currentPage;
  const SetCurrentPage(this.currentPage);
}

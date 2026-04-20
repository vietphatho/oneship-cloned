import 'package:oneship_mobile/core/base/resource.dart';

abstract class ForgotPasswordState {
  const ForgotPasswordState();
}

class ForgotPasswordInitState extends ForgotPasswordState {
  const ForgotPasswordInitState();
}

class RequestOtpForgotPwdState extends ForgotPasswordState {
  final Resource resource;
  RequestOtpForgotPwdState(this.resource);
}

class VerifyOtpForgotPwdState extends ForgotPasswordState {
  final Resource resource;
  VerifyOtpForgotPwdState(this.resource);
}

class ResetPasswordState extends ForgotPasswordState {
  final Resource resource;
  ResetPasswordState(this.resource);
}

class CurrentPageState extends ForgotPasswordState {
  final int currentPage;

  CurrentPageState(this.currentPage);
}

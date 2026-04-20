import 'package:oneship_mobile/features/auth/data/models/request/request_register_account.dart';

abstract class AuthEvent {
  const AuthEvent();
}

class LoginEvent extends AuthEvent {
  final String userLogin;
  final String password;

  LoginEvent(this.userLogin, this.password);
}

class AuthLogOutEvent extends AuthEvent {
  const AuthLogOutEvent();
}

class RegisterAccountEvent extends AuthEvent {
  const RegisterAccountEvent();
}

class SetRegisterDataEvent extends AuthEvent {
  final RequestRegisterAccount request;

  SetRegisterDataEvent(this.request);
}

class GenOtpCodeEvent extends AuthEvent {
  final String phoneNumber;

  GenOtpCodeEvent(this.phoneNumber);
}

class AuthUpdateFcmTokenEvent extends AuthEvent {
  final String token;

  AuthUpdateFcmTokenEvent(this.token);
}

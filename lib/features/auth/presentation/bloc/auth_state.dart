import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitialState extends AuthState {
  const AuthInitialState();
}

class AuthLoadingState extends AuthState {
  const AuthLoadingState();
}

class AuthSuccessState extends AuthState {
  const AuthSuccessState();
}

class AuthErrorState extends AuthState {
  const AuthErrorState();
}

class CurrentRegistrationState extends AuthState {}

class GenOtpCodeState extends AuthState {
  final Resource<OtpResult> resource;
  const GenOtpCodeState(this.resource);
}

class RegisterAccountState extends AuthState {
  final Resource resource;
  RegisterAccountState(this.resource);
}

class AuthLoginState extends AuthState {
  final Resource resourceLogin;

  AuthLoginState(this.resourceLogin);
}

class AuthLogOutState extends AuthState {
  final Resource resource;

  AuthLogOutState(this.resource);
}

class AuthUpdatedFcmTokenState extends AuthState {
  final Resource resource;

  AuthUpdatedFcmTokenState(this.resource);
}

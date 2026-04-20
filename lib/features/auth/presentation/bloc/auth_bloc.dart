import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/network/token_manager.dart';
import 'package:oneship_mobile/core/services/push_notification.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/features/auth/data/models/request/login_request.dart';
import 'package:oneship_mobile/features/auth/data/models/request/request_register_account.dart';
import 'package:oneship_mobile/features/auth/data/models/request/update_fcm_token_request.dart';
import 'package:oneship_mobile/features/auth/data/models/response/login_response.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/auth/data/repository/auth_repository.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_forgot_password.dart';

@lazySingleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  late LoginResponse _authResult;
  LoginResponse get authResult => _authResult;

  RequestRegisterAccount _requestRegisterAccount =
      const RequestRegisterAccount();
  RequestRegisterAccount get requestRegisterAccount => _requestRegisterAccount;

  Resource<OtpResult> _otpResource = Resource.loading();
  Resource<OtpResult> get otpResource => _otpResource;

  final RequestForgotPassword _forgotPassword = const RequestForgotPassword();
  RequestForgotPassword get forgotPassword => _forgotPassword;

  final _defaultOtp = "1234";

  AuthBloc(this._authRepository) : super(const AuthInitialState()) {
    on<LoginEvent>(_loginEvent);
    on<RegisterAccountEvent>(_registerAccountEvent);
    on<SetRegisterDataEvent>(_setRegisterDataEvent);
    on<GenOtpCodeEvent>(_genOtpCodeEvent);
    on<AuthLogOutEvent>(_onLogOutEvent);
    on<AuthUpdateFcmTokenEvent>(_onUpdateFcmTokenEvent);
  }

  //login event
  Future<void> _loginEvent(LoginEvent event, Emitter emit) async {
    try {
      emit(AuthLoginState(Resource.loading()));
      LoginRequest request = LoginRequest(
        username: event.userLogin,
        password: event.password,
      );
      final response = await _authRepository.login(request);
      if (response.data != null) {
        _authResult = response.data!;

        await TokenManager().saveTokens(
          _authResult.accessToken!,
          _authResult.refreshToken!,
        );
        await PushNotification.registerNewFcmToken();
      }
      emit(AuthLoginState(response));
    } catch (e) {
      emit(AuthLoginState(Resource.error("server_error", 500)));
    }
  }

  //register account with phone & password
  Future<void> _registerAccountEvent(
    RegisterAccountEvent event,
    Emitter emit,
  ) async {
    try {
      emit(RegisterAccountState(Resource.loading()));
      final response = await _authRepository.registerAccount(
        _requestRegisterAccount.copyWith(otp: _defaultOtp),
      );
      emit(RegisterAccountState(response));
    } catch (e) {
      emit(RegisterAccountState(Resource.error("Server error", 500)));
    }
  }

  //cache registration data
  void _setRegisterDataEvent(SetRegisterDataEvent event, Emitter emit) {
    _requestRegisterAccount = event.request;
    emit(CurrentRegistrationState());
  }

  //gen otp code
  void _genOtpCodeEvent(GenOtpCodeEvent event, Emitter emit) async {
    try {
      emit(GenOtpCodeState(Resource.loading()));
      final response = await _authRepository.genOtpCode(event.phoneNumber);
      _otpResource = response;
      emit(GenOtpCodeState(_otpResource));
    } catch (e) {
      _otpResource = Resource.error("Server error", 500);
      emit(GenOtpCodeState(_otpResource));
    }
  }

  FutureOr<void> _onLogOutEvent(
    AuthLogOutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLogOutState(Resource.loading()));
    final response = await _authRepository.logout();
    if (response.state == Result.success) {
      await TokenManager().clearTokens();
      await SecureStorage.deleteSecureData(KeyStorage.userId);
      await Future.delayed(const Duration(seconds: 1));
    }
    emit(AuthLogOutState(response));
  }

  FutureOr<void> _onUpdateFcmTokenEvent(
    AuthUpdateFcmTokenEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthUpdatedFcmTokenState(Resource.loading()));
    UpdateFcmTokenRequest request = UpdateFcmTokenRequest(token: event.token);
    final response = await _authRepository.updateFcmToken(request);
    emit(AuthUpdatedFcmTokenState(response));
  }

  void logIn({required String phoneNumber, required String password}) {
    add(LoginEvent(phoneNumber, password));
  }

  void logOut() {
    add(const AuthLogOutEvent());
  }

  void register() {
    add(const RegisterAccountEvent());
  }

  void updateFcmToken(String token) {
    add(AuthUpdateFcmTokenEvent(token));
  }
}

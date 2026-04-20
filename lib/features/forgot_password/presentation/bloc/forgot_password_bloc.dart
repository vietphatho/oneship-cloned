import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_forgot_password.dart';
import 'package:oneship_mobile/features/forgot_password/data/repository/forgot_password_repository.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_event.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_state.dart';

@lazySingleton
class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  final ForgotPasswordRepository _repository;

  int _currentPage = 0;
  int get currentPage => _currentPage;

  int _retryAfter = 0;
  int get retryAfter => _retryAfter;

  RequestForgotPassword _forgotPassword = const RequestForgotPassword();
  RequestForgotPassword get forgotPassword => _forgotPassword;

  ForgotPasswordBloc(this._repository)
    : super(const ForgotPasswordInitState()) {
    on<RequestOtpForgotPwdEvent>(_requestOtpForgotPwd);
    on<VerifyOtpForgotPwdEvent>(_verifyOtpForgotPwd);
    on<ResetPasswordEvent>(_resetPassword);
    on<SetCurrentPage>(_setCurrentPage);
  }

  void _setCurrentPage(SetCurrentPage event, Emitter emit) {
    _currentPage = event.currentPage;
    emit(CurrentPageState(_currentPage));
  }

  void updatePage(int page) {
    add(SetCurrentPage(page));
  }

  Future<void> _requestOtpForgotPwd(
    RequestOtpForgotPwdEvent event,
    Emitter emit,
  ) async {
    _retryAfter = 0;
    emit(RequestOtpForgotPwdState(Resource.loading()));
    final response = await _repository.requestOtpForgotPwd(event.phoneNumber);
    if (response.err is OtpError) {
      OtpError otpError = response.err;
      _retryAfter = otpError.retryAfter;
    }
    _forgotPassword = _forgotPassword.copyWith(phone: event.phoneNumber);
    emit(RequestOtpForgotPwdState(response));
  }

  Future<void> _verifyOtpForgotPwd(
    VerifyOtpForgotPwdEvent event,
    Emitter emit,
  ) async {
    emit(VerifyOtpForgotPwdState(Resource.loading()));
    final response = await _repository.verifyOtpForgotPwd(
      event.requestVerifyOtp,
    );
    _forgotPassword = _forgotPassword.copyWith(otp: event.requestVerifyOtp.otp);
    emit(VerifyOtpForgotPwdState(response));
  }

  Future<void> _resetPassword(ResetPasswordEvent event, Emitter emit) async {
    emit(ResetPasswordState(Resource.loading()));

    final response = await _repository.resetPassword(
      event.requestResetPassword,
    );
    emit(ResetPasswordState(response));
  }
}

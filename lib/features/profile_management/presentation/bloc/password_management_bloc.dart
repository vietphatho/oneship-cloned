import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/create_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/verify_otp_request.dart';
import 'package:oneship_mobile/features/profile_management/data/repository/profile_management_repository.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_event.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_state.dart';

@lazySingleton
class PasswordManagementBloc
    extends Bloc<PasswordManagementEvent, PasswordManagementState> {
  PasswordManagementBloc(this._repository)
    : super(PasswordManagementSendOtpState(Resource.loading())) {
    on<PasswordManagementSubmitEvent>(_onSubmitChangePw);
    on<PasswordManagementCreateSecondPwSendOtpEvent>(_onSendOtpEvent);
    on<PasswordManagementCreateSecondPwVerifyOtpEvent>(_onVerifiedOtp);
    on<PasswordManagementCreateSecondPWEvent>(_onCreateSecondPW);
    on<PasswordManagementChangeSecondPwSendOtpEvent>(_onChangeSecondPwSendOtpEvent);
    on<PasswordManagementChangeSecondPwVerifyOtpEvent>(_onChangeSecondPwVerifiedOtp);
    on<PasswordManagementChangeSecondPWEvent>(_onChangeSecondPW);
  }

  final ProfileManagementRepository _repository;

  // data
  String currentPw = "";
  String currentSecondPw = "";
  String secondPw = "";
  String newPw = "";

  String _phoneNum = "";
  String _otp = "";
  final String _defaultOtp = "1234";

  FutureOr<void> _onSendOtpEvent(
    PasswordManagementCreateSecondPwSendOtpEvent event,
    Emitter<PasswordManagementState> emit,
  ) async {
    final res = await _repository.getOtpCode(event.phoneNumber);
    if (kDebugMode) {
      print(res.data?.otp);
    }
    emit(PasswordManagementSendOtpState(res));
  }

  FutureOr<void> _onVerifiedOtp(
    PasswordManagementCreateSecondPwVerifyOtpEvent event,
    Emitter<PasswordManagementState> emit,
  ) async {
    emit(PasswordManagementVerifiedOtpState(Resource.loading()));
    final res = await _repository.verifyOtp(event.request);
    emit(PasswordManagementVerifiedOtpState(res));
  }

  FutureOr<void> _onCreateSecondPW(
    PasswordManagementCreateSecondPWEvent event,
    Emitter<PasswordManagementState> emit,
  ) async {
    emit(PasswordManagementCreateSecondPWState(Resource.loading()));
    final res = await _repository.createSecondPassword(event.request);
    emit(PasswordManagementCreateSecondPWState(res));
  }

  FutureOr<void> _onSubmitChangePw(
    PasswordManagementSubmitEvent event,
    Emitter<PasswordManagementState> emit,
  ) async {
    emit(PasswordManagementSubmitedState(Resource.loading()));
    final res = await _repository.changePassword(event.request);
    emit(PasswordManagementSubmitedState(res));
  }

  FutureOr<void> _onChangeSecondPwSendOtpEvent(
    PasswordManagementChangeSecondPwSendOtpEvent event,
    Emitter<PasswordManagementState> emit,
  ) async {
    final res = await _repository.sendOtpChangeSecondPw(event.phoneNumber);
    if (kDebugMode) {
      print(res.data?.otp);
    }
    emit(PasswordManagementChangeSecondPwSendOtpState(res));
  }

  FutureOr<void> _onChangeSecondPwVerifiedOtp(
    PasswordManagementChangeSecondPwVerifyOtpEvent event,
    Emitter<PasswordManagementState> emit,
  ) async {
    emit(PasswordManagementChangeSecondPwVerifiedOtpState(Resource.loading()));
    final res = await _repository.verifyOtpChangeSecondPw(event.request);
    emit(PasswordManagementChangeSecondPwVerifiedOtpState(res));
  }

  FutureOr<void> _onChangeSecondPW(
    PasswordManagementChangeSecondPWEvent event,
    Emitter<PasswordManagementState> emit,
  ) async {
    emit(PasswordManagementChangeSecondPWState(Resource.loading()));
    final res = await _repository.changeSecondPassword(event.request);
    emit(PasswordManagementChangeSecondPWState(res));
  }

  //

  void sendOtp(String phoneNumber) {
    _phoneNum = phoneNumber;
    add(PasswordManagementCreateSecondPwSendOtpEvent(phoneNumber));
  }

  void verifyOtp(String otp) {
    _otp = otp;
    VerifyOtpRequest request = VerifyOtpRequest(phone: _phoneNum, otp: _otp);
    add(PasswordManagementCreateSecondPwVerifyOtpEvent(request));
  }

  void createSecondPw({required String phoneNum, required String secondPw}) {
    CreateSecondPasswordRequest request = CreateSecondPasswordRequest(
      // phone: _phoneNum,
      // otp: _otp,
      phone: phoneNum,
      otp: _defaultOtp,
      secondPassword: secondPw,
    );
    add(PasswordManagementCreateSecondPWEvent(request));
  }

  void sendOtpChangeSecondPw(String phoneNumber) {
    _phoneNum = phoneNumber;
    add(PasswordManagementChangeSecondPwSendOtpEvent(phoneNumber));
  }

  void verifyOtpChangeSecondPw(String otp) {
    _otp = otp;
    VerifyOtpRequest request = VerifyOtpRequest(phone: _phoneNum, otp: _otp);
    add(PasswordManagementChangeSecondPwVerifyOtpEvent(request));
  }

  void changeSecondPw({
    required String phoneNum,
    required String currentPw,
    required String curSecondPw,
    required String newSecondPw,
  }) {
    ChangeSecondPasswordRequest request = ChangeSecondPasswordRequest(
      // phone: _phoneNum,
      // otp: _otp,
      phone: phoneNum,
      otp: _defaultOtp,
      currentPassword: currentPw,
      currentSecondPassword: curSecondPw,
      newSecondPassword: newSecondPw,
    );
    add(PasswordManagementChangeSecondPWEvent(request));
  }

  void changePw() {
    ChangePasswordRequest request = ChangePasswordRequest(
      currentPassword: currentPw,
      secondPassword: secondPw,
      newPassword: newPw,
    );
    add(PasswordManagementSubmitEvent(request));
  }
}

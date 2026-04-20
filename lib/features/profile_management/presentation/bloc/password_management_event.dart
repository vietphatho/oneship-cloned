import 'package:oneship_mobile/features/profile_management/data/models/request/change_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/create_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/verify_otp_request.dart';

abstract class PasswordManagementEvent {
  const PasswordManagementEvent();
}

class PasswordManagementSubmitEvent extends PasswordManagementEvent {
  final ChangePasswordRequest request;

  const PasswordManagementSubmitEvent(this.request);
}

class PasswordManagementCreateSecondPwSendOtpEvent extends PasswordManagementEvent {
  final String phoneNumber;

  const PasswordManagementCreateSecondPwSendOtpEvent(this.phoneNumber);
}

class PasswordManagementCreateSecondPwVerifyOtpEvent extends PasswordManagementEvent {
  final VerifyOtpRequest request;

  PasswordManagementCreateSecondPwVerifyOtpEvent(this.request);
}

class PasswordManagementCreateSecondPWEvent extends PasswordManagementEvent {
  final CreateSecondPasswordRequest request;

  PasswordManagementCreateSecondPWEvent(this.request);
}

class PasswordManagementChangeSecondPwSendOtpEvent extends PasswordManagementEvent {
  final String phoneNumber;

  const PasswordManagementChangeSecondPwSendOtpEvent(this.phoneNumber);
}

class PasswordManagementChangeSecondPwVerifyOtpEvent extends PasswordManagementEvent {
  final VerifyOtpRequest request;

  PasswordManagementChangeSecondPwVerifyOtpEvent(this.request);
}

class PasswordManagementChangeSecondPWEvent extends PasswordManagementEvent {
  final ChangeSecondPasswordRequest request;

  PasswordManagementChangeSecondPWEvent(this.request);
}

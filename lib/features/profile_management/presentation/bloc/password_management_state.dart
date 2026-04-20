import 'package:oneship_mobile/core/base/resource.dart';

abstract class PasswordManagementState {
  const PasswordManagementState();
}

class PasswordManagementSubmitedState extends PasswordManagementState {
  final Resource resource;

  PasswordManagementSubmitedState(this.resource);
}

class PasswordManagementSendOtpState extends PasswordManagementState {
  final Resource resource;

  const PasswordManagementSendOtpState(this.resource);
}

class PasswordManagementVerifiedOtpState extends PasswordManagementState {
  final Resource resource;

  PasswordManagementVerifiedOtpState(this.resource);
}

class PasswordManagementCreateSecondPWState extends PasswordManagementState {
  final Resource resource;

  PasswordManagementCreateSecondPWState(this.resource);
}

class PasswordManagementChangeSecondPwSendOtpState extends PasswordManagementState {
  final Resource resource;

  const PasswordManagementChangeSecondPwSendOtpState(this.resource);
}

class PasswordManagementChangeSecondPwVerifiedOtpState extends PasswordManagementState {
  final Resource resource;

  PasswordManagementChangeSecondPwVerifiedOtpState(this.resource);
}

class PasswordManagementChangeSecondPWState extends PasswordManagementState {
  final Resource resource;

  PasswordManagementChangeSecondPWState(this.resource);
}

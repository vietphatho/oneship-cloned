abstract class ProfileManagementEvent {
  const ProfileManagementEvent();
}

class ProfileManagementInitEvent extends ProfileManagementEvent {
  const ProfileManagementInitEvent();
}

class ProfileManagementChangePWSendOtpEvent extends ProfileManagementEvent {
  final String phoneNumber;

  const ProfileManagementChangePWSendOtpEvent(this.phoneNumber);
}

class ProfileManagementChangePWVerifyingEvent extends ProfileManagementEvent {
  const ProfileManagementChangePWVerifyingEvent();
}

class ProfileManagementResetPWEvent extends ProfileManagementEvent {
  const ProfileManagementResetPWEvent();
}

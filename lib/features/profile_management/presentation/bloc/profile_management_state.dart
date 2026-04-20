import 'package:oneship_mobile/core/base/resource.dart';

abstract class ProfileManagementState {
  const ProfileManagementState();
}

class ProfileManagementInittedState extends ProfileManagementState {
  final Resource<bool> resource;

  const ProfileManagementInittedState(this.resource);
}

class ProfileManagementChangePWVerifiedState extends ProfileManagementState {
  final Resource<Null> resource;

  const ProfileManagementChangePWVerifiedState(this.resource);
}

class ProfileManagementResetPWState extends ProfileManagementState {
  final Resource<bool> resource;

  const ProfileManagementResetPWState(this.resource);
}

import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';

abstract class UserState {
  const UserState();
}

class UserRegistrationInitState extends UserState {
  final Resource resource;
  const UserRegistrationInitState(this.resource);
}

class UserRegistrationByDocumentTypeState extends UserState {}

class GetUserInfoState extends UserState {
  final Resource<UserModel> resource;

  GetUserInfoState(this.resource);
}

class UserGetDocumentsState extends UserState {
  final Resource resource;

  UserGetDocumentsState(this.resource);
}

class UserBankDataFetchedState extends UserState {
  final Resource resource;

  UserBankDataFetchedState(this.resource);
}

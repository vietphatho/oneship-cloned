abstract class UserEvent {
  const UserEvent();
}

class UserGetDocumentsEvent extends UserEvent {
  const UserGetDocumentsEvent();
}

class GetUserInfoEvent extends UserEvent {
  const GetUserInfoEvent();
}

class UserFetchBankDataEvent extends UserEvent {
  const UserFetchBankDataEvent();
}

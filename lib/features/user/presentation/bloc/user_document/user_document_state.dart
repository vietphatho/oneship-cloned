import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_registration.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';

abstract class UserDocumentState {
  const UserDocumentState();
}

class UserDocumentInitial extends UserDocumentState {
  const UserDocumentInitial();
}

class IDInfoTypeChosenState extends UserDocumentState {
  final String documentType;

  const IDInfoTypeChosenState(this.documentType);
}

class IDInfoStepState extends UserDocumentState {
  final UploadIdInfoStep currentStep;

  const IDInfoStepState(this.currentStep);
}

class DocumentStepState extends UserDocumentState {
  final UserDocumentStep currentDocumentStep;

  const DocumentStepState(this.currentDocumentStep);
}

class PhotoSelectorState extends UserDocumentState {
  final PhotoSelector photoSelector;
  const PhotoSelectorState(this.photoSelector);
}

class CreateUserRelativeState extends UserDocumentState {
  final Resource resource;

  CreateUserRelativeState(this.resource);
}

class AddBankAccountState extends UserDocumentState {
  final Resource resource;

  AddBankAccountState(this.resource);
}

class AddUserDocumentState extends UserDocumentState {
  final Resource resource;

  AddUserDocumentState(this.resource);
}

class CheckDocumentState extends UserDocumentState {
  final CheckDocumentResult? documentResult;

  CheckDocumentState(this.documentResult);
}

class CurrentDocumentState extends UserDocumentState {
  final RequestUserRegistration currentDocument;

  CurrentDocumentState(this.currentDocument);
}

class UserDocumentPhotoCapturedState extends UserDocumentState {
  final Resource<String> imagePath;

  UserDocumentPhotoCapturedState(this.imagePath);
}

class UserDocumentHandleFrontNationalIDCardState extends UserDocumentState {
  final Resource data;

  const UserDocumentHandleFrontNationalIDCardState(this.data);
}

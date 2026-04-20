import 'dart:ui';

import 'package:oneship_mobile/features/user/data/models/cropped_image_info.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_bank_account.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_registration.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_relative.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';

abstract class UserDocumentEvent {
  const UserDocumentEvent();
}

class ChooseIDInfoTypeEvent extends UserDocumentEvent {
  final String type;

  const ChooseIDInfoTypeEvent(this.type);
}

class IDInfoStepEvent extends UserDocumentEvent {
  final UploadIdInfoStep currentStep;
  const IDInfoStepEvent(this.currentStep);
}

class DocumentStepEvent extends UserDocumentEvent {
  final UserDocumentStep currentDocumentStep;
  const DocumentStepEvent(this.currentDocumentStep);
}

class SetPhotoSelectorEvent extends UserDocumentEvent {
  final PhotoSelector photoSelector;
  const SetPhotoSelectorEvent(this.photoSelector);
}

class ClearUserDocumentEvent extends UserDocumentEvent {
  const ClearUserDocumentEvent();
}

class AddUserDocumentEvent extends UserDocumentEvent {
  const AddUserDocumentEvent();
}

class CreateUserRelativeEvent extends UserDocumentEvent {
  final RequestUserRelative requestUserRelative;

  CreateUserRelativeEvent(this.requestUserRelative);
}

class AddBankAccount extends UserDocumentEvent {
  final RequestBankAccount requestBankAccount;

  AddBankAccount(this.requestBankAccount);
}

class UpdateDocumentsStatus extends UserDocumentEvent {
  final CheckDocumentResult documentResult;

  UpdateDocumentsStatus(this.documentResult);
}

class SetDocumentData extends UserDocumentEvent {
  final RequestUserRegistration document;

  SetDocumentData(this.document);
}

class UserDocumentCaptureAndCropPhotoEvent extends UserDocumentEvent {
  final CroppedImageInfo? nativeCropInfo;
  final Rect? cropRect;
  final Size? previewSize;

  const UserDocumentCaptureAndCropPhotoEvent(
    this.nativeCropInfo,
    this.cropRect,
    this.previewSize,
  );
}

class UserDocumentHandleFrontNationalIDCardEvent extends UserDocumentEvent {
  const UserDocumentHandleFrontNationalIDCardEvent();
}

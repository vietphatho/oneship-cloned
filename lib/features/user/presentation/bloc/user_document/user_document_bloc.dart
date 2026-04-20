import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/core/utils/image_handler.dart';
import 'package:oneship_mobile/core/utils/logger.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/data/models/cropped_image_info.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_registration.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_relative.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:oneship_mobile/features/user/data/repository/user_repository.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_event.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';

enum UploadIdInfoStep {
  idSample,
  frontSide,
  reviewFrontSide,
  backSide,
  reviewBackSide,
  selfie,
  reviewSelfie,
  reviewInfo,
}

enum PhotoSelector { front, back }

enum UserDocumentStep { uploadIdInfo, relativeInformation, bankAccount }

@lazySingleton
class UserDocumentBloc extends Bloc<UserDocumentEvent, UserDocumentState> {
  final UserRepository _repository;

  final UserBloc _userBloc = getIt.get();

  UserDocumentStep _currentDocumentStep = UserDocumentStep.uploadIdInfo;
  UserDocumentStep get currentDocumentStep => _currentDocumentStep;
  RequestUserRegistration _requestDocument = const RequestUserRegistration();
  RequestUserRegistration get requestDocument => _requestDocument;
  RequestUserRelative _userRelative = const RequestUserRelative();
  RequestUserRelative get userRelative => _userRelative;

  String? _documentType;
  String? get documentType => _documentType;

  UploadIdInfoStep? _selectedUploadIdInfoStep;
  UploadIdInfoStep? get selectedUploadIdInfoStep => _selectedUploadIdInfoStep;

  PhotoSelector _selectedPhotoSelector = PhotoSelector.front;
  PhotoSelector get selectedPhotoSelector => _selectedPhotoSelector;

  String _selfiePath = "";
  String get selfiePath => _selfiePath;

  final Map<String, String> _mapDocumentId = {
    DocumentType.NATIONAL_ID: "",
    DocumentType.DRIVING_LICENSE: "",
  };

  Map<String, String> get mapDocumentId => _mapDocumentId;

  final Map<String, Map<PhotoSelector, String>> _photoPaths = {
    DocumentType.NATIONAL_ID: {PhotoSelector.front: "", PhotoSelector.back: ""},
    DocumentType.DRIVING_LICENSE: {
      PhotoSelector.front: "",
      PhotoSelector.back: "",
    },
  };

  Map<String, Map<PhotoSelector, String>> get photoPaths => _photoPaths;

  String get photoPath =>
      _photoPaths[_documentType]![_selectedPhotoSelector] ?? "";

  final UserManager _userManager = getIt.get<UserManager>();

  UserDocumentBloc(this._repository) : super(const UserDocumentInitial()) {
    on<ChooseIDInfoTypeEvent>(_onDocumentTypeChosen);
    on<IDInfoStepEvent>(_onIDInfoStep);
    on<DocumentStepEvent>(_onDocumentStep);
    on<SetPhotoSelectorEvent>(_onSetPhotoSelector);
    on<AddUserDocumentEvent>(_addUserDocument);
    on<CreateUserRelativeEvent>(_createUserRelative);
    on<AddBankAccount>(_addBankAccount);
    on<SetDocumentData>(_setDocumentData);
    on<UserDocumentCaptureAndCropPhotoEvent>(_onCaptureAndCrop);
    on<UserDocumentHandleFrontNationalIDCardEvent>(_onHandleFrontNationalCard);
  }

  Future<void> checkDocument(String id) async {
    final response = await _repository.checkDocument(id);
    if (response.data != null) {
      updateDocumentResult(response.data!);
    }
  }

  void _setDocumentData(SetDocumentData event, Emitter emit) {
    _requestDocument = event.document;
    emit(CurrentDocumentState(_requestDocument));
  }

  void _addUserDocument(AddUserDocumentEvent event, Emitter emit) async {
    emit(AddUserDocumentState(Resource.loading()));
    final user = getIt<UserManager>();
    logger.e(_requestDocument.toJson());
    if (_mapDocumentId[_documentType] != null &&
        _mapDocumentId[_documentType]!.isNotEmpty) {
      final response = await _repository.updateUserDocument(
        user.currentUser!.id!,
        _mapDocumentId[_documentType]!,
        _requestDocument,
      );
      emit(AddUserDocumentState(response));
    } else {
      final response = await _repository.addUserDocument(
        user.currentUser!.id!,
        _requestDocument,
      );
      if (response.state == Result.success) {
        _mapDocumentId[_documentType!] = response.data["id"];
        if (_documentType == DocumentType.NATIONAL_ID) {
          final updateDocument = _userManager.documentResult!.copyWith(
            hasNationalId: true,
          );
          updateDocumentResult(updateDocument);
          final responseAvatar = await _repository.updateUserAvatar(
            user.currentUser!.id!,
            _selfiePath,
          );
          emit(AddUserDocumentState(responseAvatar));
        } else {
          final updateDocument = _userManager.documentResult!.copyWith(
            hasDrivingLicense: true,
          );
          updateDocumentResult(updateDocument);
          emit(AddUserDocumentState(response));
        }
        _userBloc.fetchUserInfo();
      } else {
        emit(AddUserDocumentState(response));
      }
    }
  }

  void _createUserRelative(CreateUserRelativeEvent event, Emitter emit) async {
    emit(CreateUserRelativeState(Resource.loading()));
    final id = await SecureStorage.getSecureData(KeyStorage.userId);
    final response = await _repository.createUserRelative(
      id!,
      event.requestUserRelative,
    );
    if (response.state == Result.success) {
      _userRelative = event.requestUserRelative;
      final updateDocument = _userManager.documentResult!.copyWith(
        hasUserRelationship: true,
      );
      updateDocumentResult(updateDocument);
    }
    emit(CreateUserRelativeState(response));
  }

  void _addBankAccount(AddBankAccount event, Emitter emit) async {
    emit(AddBankAccountState(Resource.loading()));
    final id = await SecureStorage.getSecureData(KeyStorage.userId);
    final response = await _repository.addBankAccount(
      id!,
      event.requestBankAccount,
    );
    if (response.state == Result.success) {
      final updateDocument = _userManager.documentResult!.copyWith(
        hasPaymentCard: true,
        isFull: true,
      );
      updateDocumentResult(updateDocument);
    }
    emit(AddBankAccountState(response));
  }

  void _onDocumentTypeChosen(ChooseIDInfoTypeEvent event, Emitter emit) {
    _documentType = event.type;
    _requestDocument = const RequestUserRegistration();
    emit(IDInfoTypeChosenState(event.type));
  }

  void _onIDInfoStep(IDInfoStepEvent event, Emitter emit) {
    _selectedUploadIdInfoStep = event.currentStep;
    emit(IDInfoStepState(_selectedUploadIdInfoStep!));
  }

  void _onDocumentStep(
    DocumentStepEvent event,
    Emitter<UserDocumentState> emit,
  ) {
    _currentDocumentStep = event.currentDocumentStep;
    emit(DocumentStepState(_currentDocumentStep));
  }

  void _onSetPhotoSelector(SetPhotoSelectorEvent event, Emitter emit) {
    _selectedPhotoSelector = event.photoSelector;
    emit(PhotoSelectorState(_selectedPhotoSelector));
  }

  FutureOr<void> _onCaptureAndCrop(
    UserDocumentCaptureAndCropPhotoEvent event,
    Emitter<UserDocumentState> emit,
  ) async {
    emit(UserDocumentPhotoCapturedState(Resource.loading()));
    try {
      final imagePath = await NativeService.takePhoto(
        croppedInfo: event.nativeCropInfo,
      );
      if (imagePath == null) return;

      String? finalPath = imagePath;

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final croppedImg = await ImageHandler.cropImage(
          imagePath,
          cropRect: event.cropRect!,
          previewSize: event.previewSize!,
        );

        finalPath = croppedImg.path;
      }

      setPhotoPath(finalPath);
      emit(UserDocumentPhotoCapturedState(Resource.success(finalPath)));
    } on PlatformException catch (e) {
      debugPrint('Lỗi khi chụp ảnh: $e');
      emit(UserDocumentPhotoCapturedState(Resource.error(e.toString(), 0)));
    }
  }

  FutureOr<void> _onHandleFrontNationalCard(
    UserDocumentHandleFrontNationalIDCardEvent event,
    Emitter<UserDocumentState> emit,
  ) {}

  // end region

  void chooseIDInfoType(String type) {
    add(const IDInfoStepEvent(UploadIdInfoStep.idSample));
    add(ChooseIDInfoTypeEvent(type));
  }

  void captureFrontNationalID({
    CroppedImageInfo? nativeCropInfo,
    Rect? cropRect,
    Size? previewSize,
  }) {
    add(
      UserDocumentCaptureAndCropPhotoEvent(
        nativeCropInfo,
        cropRect,
        previewSize,
      ),
    );
  }

  void handleIdInfoNextStep(UploadIdInfoStep currentStep) {
    switch (currentStep) {
      case UploadIdInfoStep.idSample:
        setPhotoSelector(PhotoSelector.front);
        add(const IDInfoStepEvent(UploadIdInfoStep.frontSide));
        break;
      case UploadIdInfoStep.frontSide:
        add(const IDInfoStepEvent(UploadIdInfoStep.reviewFrontSide));
        break;
      case UploadIdInfoStep.reviewFrontSide:
        setPhotoSelector(PhotoSelector.back);
        add(const IDInfoStepEvent(UploadIdInfoStep.backSide));
        break;
      case UploadIdInfoStep.backSide:
        add(const IDInfoStepEvent(UploadIdInfoStep.reviewBackSide));
        break;
      case UploadIdInfoStep.reviewBackSide:
        if (_documentType == DocumentType.NATIONAL_ID) {
          add(const IDInfoStepEvent(UploadIdInfoStep.selfie));
        } else {
          add(const IDInfoStepEvent(UploadIdInfoStep.reviewInfo));
        }

        break;
      case UploadIdInfoStep.selfie:
        add(const IDInfoStepEvent(UploadIdInfoStep.reviewSelfie));
        break;
      case UploadIdInfoStep.reviewSelfie:
        add(const IDInfoStepEvent(UploadIdInfoStep.reviewInfo));
        break;
      case UploadIdInfoStep.reviewInfo:
        break;
    }
  }

  void handleIdInfoBackStep(UploadIdInfoStep currentStep) {
    switch (currentStep) {
      case UploadIdInfoStep.idSample:
        break;
      case UploadIdInfoStep.frontSide:
        add(const IDInfoStepEvent(UploadIdInfoStep.idSample));
        break;
      case UploadIdInfoStep.reviewFrontSide:
        add(const IDInfoStepEvent(UploadIdInfoStep.frontSide));
        break;
      case UploadIdInfoStep.backSide:
        setPhotoPath("");
        setPhotoSelector(PhotoSelector.front);
        add(const IDInfoStepEvent(UploadIdInfoStep.reviewFrontSide));
        break;
      case UploadIdInfoStep.reviewBackSide:
        add(const IDInfoStepEvent(UploadIdInfoStep.backSide));
        break;
      case UploadIdInfoStep.selfie:
        add(const IDInfoStepEvent(UploadIdInfoStep.reviewBackSide));
        break;
      case UploadIdInfoStep.reviewSelfie:
        add(const IDInfoStepEvent(UploadIdInfoStep.selfie));
        break;
      case UploadIdInfoStep.reviewInfo:
        if (_documentType == DocumentType.NATIONAL_ID) {
          add(const IDInfoStepEvent(UploadIdInfoStep.reviewSelfie));
        } else {
          add(const IDInfoStepEvent(UploadIdInfoStep.reviewBackSide));
        }
        break;
    }
  }

  void setPhotoSelector(PhotoSelector photoSelector) {
    add(SetPhotoSelectorEvent(photoSelector));
  }

  void setDocumentData(RequestUserRegistration document) {
    add(SetDocumentData(document));
  }

  void setPhotoPath(String path) {
    _photoPaths[_documentType]![_selectedPhotoSelector] = path;
  }

  void setSelfiePath(String path) {
    _selfiePath = path;
  }

  void updateDocumentResult(CheckDocumentResult result) {
    _userManager.setDocumenResult(result);
  }
}

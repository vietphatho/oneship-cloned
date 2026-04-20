import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/data/models/national_id_card_qr_decoded.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_event.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/camera_preview.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/camera_selfie.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/id_card_sample.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/review_photo.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/review_selfie_photo.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/update_id_info.dart';

class OCRIdResult {
  final String id;
  final String? fullName;
  final String? dateOfBirth;
  final String? gender;
  final String? address;
  final String? dateOfIssue;
  final bool isRecognized;

  OCRIdResult({
    required this.id,
    this.fullName,
    this.dateOfBirth,
    this.gender,
    this.address,
    this.dateOfIssue,
    this.isRecognized = false,
  });
}

class UpdateIdCard extends StatefulWidget {
  const UpdateIdCard({super.key});

  @override
  State<UpdateIdCard> createState() => _UpdateIdCardState();
}

class _UpdateIdCardState extends State<UpdateIdCard> {
  final UserDocumentBloc _userDocumentBloc = getIt<UserDocumentBloc>();

  @override
  void initState() {
    super.initState();
    _userDocumentBloc.chooseIDInfoType(DocumentType.NATIONAL_ID);
    _userDocumentBloc.add(const IDInfoStepEvent(UploadIdInfoStep.idSample));
  }

  void _handleNextStep(UploadIdInfoStep currentStep) {
    _userDocumentBloc.handleIdInfoNextStep(currentStep);
  }

  void _handleBackStep(UploadIdInfoStep currentStep) {
    _userDocumentBloc.handleIdInfoBackStep(currentStep);
  }

  Future<void> _handleFrontNationalIDDetector(UploadIdInfoStep step) async {
    try {
      NationalIdCardQrDecoded? frontIdCard =
          await NativeService.scanNationalIDQR(_userDocumentBloc.photoPath);
      if ((frontIdCard == null || frontIdCard.id.isEmpty) && mounted) {
        String nationalIdCard = await NativeService.getTextRecognizer(
          _userDocumentBloc.photoPath,
        );
        String detectIdNumber = FunctionUtils.detectIdNumber(nationalIdCard);
        if (detectIdNumber.isEmpty && mounted) {
          CustomDialog.showErrorDialog(context, message: "upload_image_error");
          return;
        } else {
          _userDocumentBloc.setDocumentData(
            _userDocumentBloc.requestDocument.copyWith(
              documentNumber: detectIdNumber,
            ),
          );
        }
      } else {
        _userDocumentBloc.setDocumentData(
          _userDocumentBloc.requestDocument.copyWith(
            documentNumber: frontIdCard!.id,
            gender: frontIdCard.gender,
            fullName: frontIdCard.fullName,
            dateOfBirth: FunctionUtils.formatDate(frontIdCard.birthdate),
            dateOfIssue: FunctionUtils.formatDate(frontIdCard.issuanceDate),
          ),
        );
      }

      _handleNextStep(step);
    } on PlatformException {
      if (!mounted) return;
      CustomDialog.showErrorDialog(context, message: "upload_image_error");
    } catch (e) {
      if (!mounted) return;
      CustomDialog.showErrorDialog(context, message: "upload_image_error");
    }
  }

  Future<void> _handleBackNationalIDDetector(UploadIdInfoStep step) async {
    try {
      NationalIdCardQrDecoded? nationalIdCardQr =
          await NativeService.scanNationalIDQR(_userDocumentBloc.photoPath);
      if (nationalIdCardQr != null) {
        _userDocumentBloc.setDocumentData(
          _userDocumentBloc.requestDocument.copyWith(
            documentNumber: nationalIdCardQr.id,
            gender: nationalIdCardQr.gender,
            fullName: nationalIdCardQr.fullName,
            dateOfBirth: FunctionUtils.formatDate(nationalIdCardQr.birthdate),
            dateOfIssue: FunctionUtils.formatDate(
              nationalIdCardQr.issuanceDate,
            ),
          ),
        );
      }

      // String backIdCard = await NativeService.getTextRecognizer(
      //   _userDocumentBloc.photoPath,
      // );
      // bool isRecognized = FunctionUtils.detectBackIdCard(
      //   backIdCard,
      //   _userDocumentBloc.requestDocument.documentNumber!,
      // );
      // if (!isRecognized && mounted) {
      //   CustomDialog.showErrorDialog(context, message: "upload_image_error");
      //   return;
      // }
      _handleNextStep(step);
    } on PlatformException {
      if (!mounted) return;
      CustomDialog.showErrorDialog(context, message: "upload_image_error");
    }
  }

  Future<void> _handleFaceDetector(UploadIdInfoStep step) async {
    try {
      bool resultFace = await NativeService.getFaceDetector(
        _userDocumentBloc.selfiePath,
      );
      if (!mounted) return;
      if (!resultFace) {
        CustomDialog.showErrorDialog(context, message: "upload_image_error");
        return;
      }
      _handleNextStep(step);
    } on PlatformException {
      CustomDialog.showErrorDialog(context, message: "upload_image_error");
    } catch (e) {
      CustomDialog.showErrorDialog(context, message: "upload_image_error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserDocumentBloc, UserDocumentState>(
      bloc: _userDocumentBloc,
      builder: (context, state) {
        final step =
            _userDocumentBloc.selectedUploadIdInfoStep ??
            UploadIdInfoStep.idSample;
        final photoSelector = _userDocumentBloc.selectedPhotoSelector;
        switch (step) {
          case UploadIdInfoStep.idSample:
            return IDCardSample(
              onBack: () => Navigator.pop(context),
              onNext: () => _handleNextStep(step),
            );
          case UploadIdInfoStep.frontSide:
            return CameraView(
              type: "CCCD",
              selector: photoSelector,
              onBack: () => _handleBackStep(step),
              onNext: () => _handleNextStep(step),
            );
          case UploadIdInfoStep.reviewFrontSide:
            return ReviewPhoto(
              type: "CCCD",
              selector: photoSelector,
              onBack: () => _handleBackStep(step),
              onNext: () => _handleFrontNationalIDDetector(step),
            );
          case UploadIdInfoStep.backSide:
            return CameraView(
              type: "CCCD",
              selector: photoSelector,
              onBack: () => _handleBackStep(step),
              onNext: () => _handleNextStep(step),
            );
          case UploadIdInfoStep.reviewBackSide:
            return ReviewPhoto(
              selector: photoSelector,
              type: "CCCD",
              onBack: () => _handleBackStep(step),
              onNext: () => _handleBackNationalIDDetector(step),
            );
          case UploadIdInfoStep.selfie:
            return CameraSelfiePage(
              onBack: () => _handleBackStep(step),
              onNext: () => _handleNextStep(step),
            );
          case UploadIdInfoStep.reviewSelfie:
            return ReviewSelfiePhoto(
              onBack: () => _handleBackStep(step),
              onNext: () => _handleFaceDetector(step),
            );
          case UploadIdInfoStep.reviewInfo:
            return UpdateIdInfo(onBack: () => _handleBackStep(step));
        }
      },
    );
  }
}

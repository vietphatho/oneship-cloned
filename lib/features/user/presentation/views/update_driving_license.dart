// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/logger.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_event.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/camera_preview.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/driving_license_info.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/driving_license_sample.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/review_photo.dart';

class UpdateDrivingLicense extends StatefulWidget {
  const UpdateDrivingLicense({super.key});

  @override
  State<UpdateDrivingLicense> createState() => _UpdateDrivingLicenseState();
}

class _UpdateDrivingLicenseState extends State<UpdateDrivingLicense> {
  final UserDocumentBloc _userDocumentBloc = getIt<UserDocumentBloc>();

  @override
  void initState() {
    super.initState();
    _userDocumentBloc.chooseIDInfoType(DocumentType.DRIVING_LICENSE);
    _userDocumentBloc.add(const IDInfoStepEvent(UploadIdInfoStep.idSample));
  }

  void _handleNextStep(UploadIdInfoStep currentStep) {
    _userDocumentBloc.handleIdInfoNextStep(currentStep);
  }

  void _handleBackStep(UploadIdInfoStep currentStep) {
    _userDocumentBloc.handleIdInfoBackStep(currentStep);
  }

  Future<void> _handleFrontDrivingLicenseDetector(UploadIdInfoStep step) async {
    try {
      String frontIdCard = await NativeService.getTextRecognizer(
        _userDocumentBloc.photoPath,
      );
      final id = FunctionUtils.detectLicenseCard(frontIdCard);
      if (id.isEmpty && mounted) {
        CustomDialog.showErrorDialog(context, message: "upload_image_error");
        return;
      }
      logger.f(id);

      _userDocumentBloc.add(
        SetDocumentData(
          _userDocumentBloc.requestDocument.copyWith(documentNumber: id),
        ),
      );
      _handleNextStep(step);
    } on PlatformException {
      if (!mounted) return;
      CustomDialog.showErrorDialog(context, message: "upload_image_error");
    } catch (e) {
      if (!mounted) return;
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
            return DrivingLicenseSample(
              onBack: () => Navigator.pop(context),
              onNext: () => _handleNextStep(step),
            );
          case UploadIdInfoStep.frontSide:
            return CameraView(
              type: "GPLX",
              selector: photoSelector,
              onBack: () => _handleBackStep(step),
              onNext: () => _handleNextStep(step),
            );
          case UploadIdInfoStep.reviewFrontSide:
            return ReviewPhoto(
              type: "GPLX",
              selector: photoSelector,
              onBack: () => _handleBackStep(step),
              onNext: () => _handleFrontDrivingLicenseDetector(step),
            );
          case UploadIdInfoStep.backSide:
            return CameraView(
              type: "GPLX",
              selector: photoSelector,
              onBack: () => _handleBackStep(step),
              onNext: () => _handleNextStep(step),
            );
          case UploadIdInfoStep.reviewBackSide:
            return ReviewPhoto(
              selector: photoSelector,
              type: "GPLX",
              onBack: () => _handleBackStep(step),
              onNext: () => _handleNextStep(step),
            );

          case UploadIdInfoStep.reviewInfo:
            return DrivingLicenseInfo(onBack: () => _handleBackStep(step));
          default:
            return Container();
        }
      },
    );
  }
}

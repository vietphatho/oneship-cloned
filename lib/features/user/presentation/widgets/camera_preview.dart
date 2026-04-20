// ignore_for_file: public_member_api_docs, sort_constructors_first
// import 'dart:ffi';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_camera_overlay.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/views/origin_camera_view.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/data/models/cropped_image_info.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';

class CameraView extends StatefulWidget {
  final Function()? onBack;
  final Function()? onNext;
  final PhotoSelector selector;
  final String type;
  const CameraView({
    super.key,
    this.onBack,
    this.onNext,
    this.type = "CCCD",
    required this.selector,
  });

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  final frameKey = GlobalKey();
  final previewFrameKey = GlobalKey();
  final UserDocumentBloc _userDocumentBloc = getIt<UserDocumentBloc>();

  Future<void> _takePhoto() async {
    final delta = 120.0;

    final previewBox =
        previewFrameKey.currentContext?.findRenderObject() as RenderBox?;
    final frameBox = frameKey.currentContext?.findRenderObject() as RenderBox?;
    if (previewBox == null || frameBox == null) return;

    final previewSize = previewBox.size;
    final framePosition = frameBox.localToGlobal(Offset.zero);
    final frameSize = frameBox.size;

    final rect = CroppedImageInfo(
      x: framePosition.dx,
      y: framePosition.dy,
      width: frameSize.width,
      height: frameSize.height,
      previewWidth: AppDimensions.getSize(context).width,
      previewHeight: AppDimensions.getSize(context).height,
    );

    _userDocumentBloc.captureFrontNationalID(
      nativeCropInfo: rect,
      cropRect: Rect.fromLTWH(
        framePosition.dx,
        framePosition.dy - delta / 2,
        frameSize.width,
        frameSize.height + delta,
      ),
      previewSize: previewSize,
    );
  }

  @override
  void dispose() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      NativeService.disposeCamera();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener(
      bloc: _userDocumentBloc,
      listenWhen: (_, state) => state is UserDocumentPhotoCapturedState,
      listener: _handleListener,
      child: Stack(
        children: [
          // Native camera view
          OriginCameraView(key: previewFrameKey),
          CustomPaint(
            size: Size.infinite,
            painter: CustomCameraOverlay(
              width: AppDimensions.getWidthIdCard(),
              height: AppDimensions.getHeightIdCard(),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Container(
              key: frameKey,
              width: AppDimensions.getWidthIdCard(),
              height: AppDimensions.getHeightIdCard(),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 0.7),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          // Button chụp
          Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: _takePhoto,
              child: Container(
                width: 65,
                height: 65,
                padding: const EdgeInsets.all(3),
                margin: EdgeInsets.only(
                  bottom: AppDimensions.getSize(context).height * 0.2,
                ),

                decoration: BoxDecoration(
                  border: Border.all(width: 3, color: Colors.white),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              margin: const EdgeInsets.only(top: kToolbarHeight / 2),
              padding: AppDimensions.mediumPaddingAll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  ),
                  const SizedBox(height: 30),
                  CustomText(
                    text:
                        widget.selector == PhotoSelector.front
                            ? "upload_front".tr(
                              namedArgs: {'type': widget.type},
                            )
                            : "upload_back".tr(
                              namedArgs: {'type': widget.type},
                            ),
                    color: Colors.white,
                    bold: true,
                  ),
                  const SizedBox(height: 10),
                  CustomText(
                    text: "capture_instruction".tr(
                      namedArgs: {'type': widget.type},
                    ),
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleListener(BuildContext context, UserDocumentState state) {
    if (state is UserDocumentPhotoCapturedState) {
      switch (state.imagePath.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          widget.onNext?.call();
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(context, message: state.imagePath.err);
      }
    }
  }
}

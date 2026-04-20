import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/base/views/origin_camera_view.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_handler.dart';
import 'package:oneship_mobile/core/utils/logger.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/data/models/cropped_image_info.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';

class CameraSelfiePage extends StatefulWidget {
  final Function()? onBack;
  final Function()? onNext;
  const CameraSelfiePage({super.key, this.onBack, this.onNext});

  @override
  State<CameraSelfiePage> createState() => _CameraSelfiePageState();
}

class _CameraSelfiePageState extends State<CameraSelfiePage> {
  String filePath = "";
  Rect? _ovalRect;
  Size? _viewSize;
  final UserDocumentBloc _userDocumentBloc = getIt.get();

  void _onFrameReady(Rect rect, Size size) {
    _ovalRect = rect;
    _viewSize = size;
  }

  /// Gửi yêu cầu chụp ảnh selfie (crop oval)
  Future<void> _takePhoto() async {
    if (_ovalRect == null || _viewSize == null) return;

    final rect = _ovalRect!;
    // final delta = 180;

    final croppedFrame = CroppedImageInfo(
      x: 0,
      y: rect.top - 70,
      width: AppDimensions.getScreenWidth(),
      height: AppDimensions.getScreenHeight() / 1.75,
      previewWidth: AppDimensions.getScreenWidth(),
      previewHeight: AppDimensions.getScreenHeight(),
    );

    try {
      String? imagePath = await NativeService.takePhoto(
        croppedInfo: croppedFrame,
      );

      logger.e(imagePath);
      if (imagePath != null && mounted) {
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          final previewSize = Size(
            AppDimensions.getScreenWidth(),
            AppDimensions.getScreenHeight(),
          );
          File? croppedImg = await ImageHandler.cropImage(
            imagePath,
            cropRect: Rect.fromLTWH(
              croppedFrame.x ?? 0,
              croppedFrame.y ?? 0,
              croppedFrame.width ?? AppDimensions.getScreenWidth(),
              croppedFrame.height ?? AppDimensions.getScreenHeight(),
            ),
            previewSize: previewSize,
          );
          _userDocumentBloc.setSelfiePath(croppedImg.path);
        } else {
          _userDocumentBloc.setSelfiePath(imagePath);
        }
        widget.onNext!();
      }
    } catch (e) {
      debugPrint('⚠️ Error taking selfie: $e');
    }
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
    final size = AppDimensions.getSize(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const OriginCameraView(isBackCamera: false),
          CameraOvalOverlay(onFrameReady: _onFrameReady),
          Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: _takePhoto,
              child: Container(
                width: 75,
                height: 75,
                padding: const EdgeInsets.all(4),
                margin: EdgeInsets.only(bottom: size.height * 0.15),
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
                  GestureDetector(
                    onTap: widget.onBack,
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const CustomText(
                    text: "Hình ảnh bản thân",
                    color: Colors.white,
                    bold: true,
                  ),
                  const SizedBox(height: 10),
                  const CustomText(
                    text: "Đảm bảo khuôn mặt của bạn nằm trong khung hình",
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
}

class CameraOvalOverlay extends StatelessWidget {
  final Function(Rect rect, Size size) onFrameReady;
  const CameraOvalOverlay({super.key, required this.onFrameReady});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);

        // Khung oval chiếm ~80% chiều ngang và 45% chiều cao
        final ovalWidth = size.width * 0.75;
        final ovalHeight = size.height * 0.4;

        // Đặt khung oval ở giữa màn hình, hơi cao lên 1 chút
        final rect = Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: ovalWidth,
          height: ovalHeight,
        );

        WidgetsBinding.instance.addPostFrameCallback((_) {
          onFrameReady(rect, size);
        });

        return IgnorePointer(
          ignoring: true,
          child: CustomPaint(size: size, painter: OvalOverlayPainter(rect)),
        );
      },
    );
  }
}

class OvalOverlayPainter extends CustomPainter {
  final Rect ovalRect;
  OvalOverlayPainter(this.ovalRect);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.black.valueOpacity(0.6);

    final path =
        Path()
          ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
          ..addOval(ovalRect)
          ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, bgPaint);

    final borderPaint =
        Paint()
          ..color = Colors.white
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;

    canvas.drawOval(ovalRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

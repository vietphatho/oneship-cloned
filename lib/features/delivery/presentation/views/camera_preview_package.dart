import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_camera_overlay.dart';
import 'package:oneship_mobile/core/base/views/origin_camera_view.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/features/user/data/models/cropped_image_info.dart';

class CameraPreviewPackage extends StatefulWidget {
  final Function(String path)? onResult;
  final Function()? onBack;
  const CameraPreviewPackage({super.key, this.onResult, this.onBack});

  @override
  State<CameraPreviewPackage> createState() => _CameraCropPageState();
}

class _CameraCropPageState extends State<CameraPreviewPackage> {
  String originImgPath = "";
  String croppedImgPath = "";

  Future<void> _takePhoto() async {
    final box = frameKey.currentContext!.findRenderObject() as RenderBox;
    final position = box.localToGlobal(Offset.zero);
    final size = box.size;
    final rect = CroppedImageInfo(
      x: position.dx,
      y: position.dy,
      width: size.width,
      height: size.height,
      previewWidth: AppDimensions.getScreenWidth(),
      previewHeight: AppDimensions.getScreenHeight(),
    );

    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final path = await NativeService.takePhoto(croppedInfo: rect);
        if (path != null && mounted) {
          setState(() {
            originImgPath = path;
            croppedImgPath = path;
          });
        }
      } else {
        final path = await NativeService.takeAndCropPhoto(croppedInfo: rect);
        if (path != null && mounted) {
          setState(() {
            Map<String, String> result = Map<String, String>.from(path);
            originImgPath = result["original"] ?? "";
            croppedImgPath = result["cropped"] ?? "";
          });
        }
      }
    } on PlatformException catch (e) {
      debugPrint('Lỗi khi chụp ảnh: $e');
    }
  }

  final frameKey = GlobalKey();

  @override
  void dispose() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      NativeService.disposeCamera();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (originImgPath.isNotEmpty)
          Image.file(
            File(originImgPath),
            width: AppDimensions.getScreenWidth(),
            height: AppDimensions.getScreenHeight(),
            fit: BoxFit.cover,
          )
        else
          const OriginCameraView(),

        CustomPaint(
          size: Size.infinite,
          painter: CustomCameraOverlay(
            width: AppDimensions.getScreenWidth() * 0.9,
            height: AppDimensions.getScreenWidth() * 0.9,
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: Container(
            key: frameKey,
            width: AppDimensions.getScreenWidth() * 0.9,
            height: AppDimensions.getScreenWidth() * 0.9,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 0.7),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        // Button chụp
        Align(
          alignment: Alignment.bottomCenter,
          child:
              originImgPath.isEmpty
                  ? GestureDetector(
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
                  )
                  : Material(
                    color: Colors.transparent,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: kToolbarHeight),
                      padding: AppDimensions.mediumPaddingAll,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CustomButton.primaryButton(
                            label: "Sử dụng hình ảnh",
                            onPressed:
                                () => widget.onResult?.call(croppedImgPath),
                          ),
                          AppSpacing.vertical(AppDimensions.smallSpacing),
                          CustomButton.secondaryButton(
                            label: "Chụp lại",
                            onPressed:
                                () => setState(() {
                                  originImgPath = "";
                                  croppedImgPath = "";
                                }),
                          ),
                        ],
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
                  child: const Icon(Icons.arrow_back_ios, color: Colors.white),
                ),
                const SizedBox(height: 30),
                const CustomText(
                  text: "Chụp hình nhận hàng",
                  color: Colors.white,
                  bold: true,
                ),
                const SizedBox(height: 10),
                const CustomText(
                  text:
                      "Đặt túi hàng của bạn vào khung và chụp ảnh. Đảm bảo ảnh không bị cắt hoặc bị lóa.",
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

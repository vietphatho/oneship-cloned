import 'package:flutter/services.dart';
import 'package:oneship_mobile/core/constants/channel_app.dart';
import 'package:oneship_mobile/features/user/data/models/cropped_image_info.dart';
import 'package:oneship_mobile/features/user/data/models/national_id_card_qr_decoded.dart';

class NativeService {
  NativeService._();

  static final MethodChannel _cameraChannel = ChannelApp.channelCamera;
  static final MethodChannel _channel = ChannelApp.methodChannel;

  /// Return image path
  static Future<String?> takePhoto({CroppedImageInfo? croppedInfo}) async {
    Map? result = await _cameraChannel.invokeMethod(
      'takePhoto',
      croppedInfo?.toJson(),
    );
    return result?["cropped"];
  }

  static Future<Map?> takeAndCropPhoto({CroppedImageInfo? croppedInfo}) async {
    return await _cameraChannel.invokeMethod(
      'takePhoto',
      croppedInfo?.toJson(),
    );
  }

  static Future<NationalIdCardQrDecoded?> scanNationalIDQR(
    String imgPath,
  ) async {
    try {
      String? rawData = await _channel.invokeMethod(
        ChannelApp.scanNationalIDQR,
        {"imgPath": imgPath},
      );
      if (rawData != null && rawData.isNotEmpty) {
        return NationalIdCardQrDecoded.fromRawData(rawData);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static void disposeCamera() {
    _cameraChannel.invokeMethod('disposeCamera');
  }

  static Future<void> openDialer(String phoneNumber) async {
    await _channel.invokeMethod(ChannelApp.methodOpenDialer, {
      "number": phoneNumber,
    });
  }

  static Future<void> playSound(String soundPath) async {
    await _channel.invokeMethod(ChannelApp.playSound, {"path": soundPath});
  }

  static Future<String> getAppVersion() async {
    return await _channel.invokeMethod(ChannelApp.getAppVersion);
  }

  static Future<String> getTextRecognizer(String imagePath) async {
    return await _channel.invokeMethod(ChannelApp.methodTextRecognizer, {
      "path": imagePath,
    });
  }

  static Future<bool> getFaceDetector(String imagePath) async {
    return await _channel.invokeMethod(ChannelApp.methodFaceDetector, {
      "path": imagePath,
    });
  }
}

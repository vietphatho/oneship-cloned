import 'package:flutter/services.dart';

class ChannelApp {
  ChannelApp._();

  // channel
  static const MethodChannel methodChannel = MethodChannel("channelApp");
  static const MethodChannel channelCamera = MethodChannel("channelCamera");
  static const MethodChannel qrScanningChannel = MethodChannel(
    "qrScanningChannel",
  );

  // view channel
  static const channelCameraPreview = 'channelCameraPreview';
  static const qrCameraViewChannel = 'qrCameraViewChannel';

  // methods
  static const methodTextRecognizer = "methodTextRecognizer";
  static const methodFaceDetector = 'methodFaceDetector';
  static const onQRScannedMethod = "onQRCodeScanned";
  static const methodOpenDialer = "methodOpenDialer";
  static const playSound = "playSound";
  static const getAppVersion = "getAppVersion";
  static const scanNationalIDQR = "scanNationalIDQR";
}

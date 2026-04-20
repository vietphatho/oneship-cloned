import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/channel_app.dart';

class QrCameraView extends StatelessWidget {
  const QrCameraView({super.key});

  // final bool isBackCamera;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return const AndroidView(
        viewType: ChannelApp.qrCameraViewChannel,
        layoutDirection: TextDirection.ltr,
        creationParamsCodec: StandardMessageCodec(),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const UiKitView(
        viewType: ChannelApp.qrCameraViewChannel,
        layoutDirection: TextDirection.ltr,
        creationParamsCodec: StandardMessageCodec(),
      );
    } else {
      return const Text('Unsupported platform');
    }
  }
}

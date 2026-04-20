import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/channel_app.dart';

class OriginCameraView extends StatelessWidget {
  const OriginCameraView({super.key, this.isBackCamera = true});

  final bool isBackCamera;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidView(
        viewType: ChannelApp.channelCameraPreview,
        layoutDirection: TextDirection.ltr,
        creationParams: {"camera": isBackCamera ? "back" : "front"},
        creationParamsCodec: const StandardMessageCodec(),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return UiKitView(
        viewType: ChannelApp.channelCameraPreview,
        layoutDirection: TextDirection.ltr,
        creationParams: {"camera": isBackCamera ? "back" : "front"},
        creationParamsCodec: const StandardMessageCodec(),
      );
    } else {
      return const Text('Unsupported platform');
    }
  }
}

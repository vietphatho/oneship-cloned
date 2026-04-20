import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/views/qr_camera_view.dart';
import 'package:oneship_mobile/core/constants/channel_app.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/services/sound_effect.dart';
import 'package:oneship_mobile/di/injection_container.dart';

class PackageScanningPage extends StatefulWidget {
  const PackageScanningPage({super.key});

  @override
  State<PackageScanningPage> createState() => _PackageScanningPageState();
}

class _PackageScanningPageState extends State<PackageScanningPage> {
  final channel = const MethodChannel("channelCameraQR");
  final SoundEffect _soundEffect = getIt.get();

  @override
  void initState() {
    super.initState();
    channel.setMethodCallHandler((call) async {
      if (call.method == ChannelApp.onQRScannedMethod) {
        final code = call.arguments as String;
        debugPrint("QR code scanned: $code");
        _soundEffect.playSuccessScanning();
        HapticFeedback.mediumImpact();
        Navigator.pop(context, code);
      }
    });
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
    return const SafeArea(
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(children: [_AppBar(), Expanded(child: QrCameraView())]),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.mediumSpacing,
        vertical: AppDimensions.smallSpacing,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: CustomText(
              text: "package_scanning".tr(),
              textStyle: AppTextStyles.appBarTitle,
              color: Colors.white,
              textAlign: TextAlign.center,
            ),
          ),
          Opacity(
            opacity: 0.0,
            child: IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

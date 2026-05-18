import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class OpenGoogleMapUseCase {
  Future<void> call(LatLng destination) async {
    Uri uri;

    if (Platform.isAndroid) {
      uri = Uri.parse(
        'google.navigation:q=${destination.latitude},${destination.longitude}',
      );
    } else {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${destination.latitude},${destination.longitude}',
      );
    }

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      AppLogger().log(e.toString());
    }
  }
}

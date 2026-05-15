import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/services/push_notification.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/views/update_id_card.dart';

class FunctionUtils {
  static String formatRemainingTime(int seconds) {
    if (seconds < 0) return "00:00";
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;

    String formatted =
        '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
    return formatted;
  }

  static String? formatLastName(String? value) {
    if (value == null) return null;
    return value.split(" ").last;
  }

  static String formatDate(String date) {
    if (date.isEmpty) return "";
    return '${date.substring(0, 2)}/${date.substring(2, 4)}/${date.substring(4)}';
  }

  static String formatDistance(int distance) {
    if (distance >= 1000) {
      return "${(distance / 1000).toStringAsFixed(1)} km";
    } else {
      return "$distance m";
    }
  }

  static String formatDuration(int duration) {
    if (duration >= 60000) {
      return "${(duration / 60000).round()}p";
    } else {
      return "${(duration / 1000).round()}s";
    }
  }

  static OCRIdResult detectFrontIdCard(String rawString) {
    if (rawString.isEmpty) return OCRIdResult(id: "");

    try {
      final parts = rawString.split('|');
      return OCRIdResult(
        id: parts[0],
        fullName: parts[2],
        dateOfBirth: formatDate(parts[3]),
        gender: parts[4],
        address: parts[5],
        dateOfIssue: formatDate(parts[6]),
        isRecognized: parts[0].isNotEmpty,
      );
    } catch (e) {
      return OCRIdResult(id: "");
    }
  }

  static bool detectBackIdCard(String result, String id) {
    return result.contains(id) && result.contains("<<<<<<");
  }

  static String detectIdNumber(String text) {
    final match = RegExp(
      r'\b(?:\d\s*){9}\b|\b(?:\d\s*){12}\b',
    ).firstMatch(text);

    if (match == null) return '';

    // bỏ khoảng trắng
    return match.group(0)!.replaceAll(RegExp(r'\s+'), '');
  }

  static String detectLicenseCard(String result) {
    String id = detectIdNumber(result);

    if (id.isEmpty || !result.contains("DRIVER'S LICENSE")) {
      return "";
    }
    return id;
  }

  static Future<dynamic> delayOnTap(dynamic Function()? function) async {
    await Future.delayed(Constant.defaultDelayOnTap);
    return function?.call();
  }

  static void handleAfterLogOut() {
    getIt<UserManager>().clearUser();
    getIt<DeliveryBloc>().close();
    getIt<HomeBloc>().close();
    getIt<MapBloc>()
      ..stopLocationListener()
      ..close();

    getIt
      ..resetLazySingleton<MapBloc>()
      ..resetLazySingleton<DeliveryBloc>()
      ..resetLazySingleton<HomeBloc>()
      ..resetLazySingleton<UserBloc>()
      ..resetLazySingleton<OrderManagementBloc>()
      ..resetLazySingleton<UserManager>()
      ..resetLazySingleton<UserDocumentBloc>();
    LocationManager.stopStream();
    PushNotification.clearToken();
  }
}

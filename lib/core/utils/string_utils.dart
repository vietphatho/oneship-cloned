import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';

class StringUtils {
  StringUtils._();

  static String formatCurrency(num amount, {bool withUnit = false}) {
    final formatter = NumberFormat('#,###');
    String formated = formatter.format(amount);
    if (withUnit) return "$formated ${Constant.currencyUnit}";
    return formated;
  }

  static String formatShortCurrency(num amount, {bool withUnit = false}) {
    String suffix = '';
    double shortAmount = amount.toDouble();

    if (amount >= 1e9) {
      shortAmount = amount / 1e9;
      suffix = 'B';
    } else if (amount >= 1e6) {
      shortAmount = amount / 1e6;
      suffix = 'M';
    } else if (amount >= 1e3) {
      shortAmount = amount / 1e3;
      suffix = 'k';
    }

    final formatter = NumberFormat('#,###.##');
    String formated = formatter.format(shortAmount);
    if (withUnit) return "$formated$suffix ${Constant.currencyUnit}";
    return "$formated$suffix";
  }

  static String getImageUrl(String shortUrl) {
    final endpoint = dotenv.env[Constant.imgEndpointKey];
    return "$endpoint/$shortUrl";
  }

  static String formatDistance(double distanceMeters) {
    if (distanceMeters == 0) return "--";
    if (distanceMeters < 1000) {
      return "${distanceMeters.toStringAsFixed(0)} m";
    } else {
      double distanceKm = distanceMeters / 1000;
      return "${distanceKm.toStringAsFixed(2)} km";
    }
  }

  static String normalize(String input) {
    const vietnamese =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡ'
        'ùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠ'
        'ÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const latin =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiioooooooooooooooo'
        'uuuuuuuuuuuuyyyyyd'
        'AAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOO'
        'UUUUUUUUUUUUYYYYYD';

    for (int i = 0; i < vietnamese.length; i++) {
      input = input.replaceAll(vietnamese[i], latin[i]);
    }
    return input.toLowerCase();
  }
}

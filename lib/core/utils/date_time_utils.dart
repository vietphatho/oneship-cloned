import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';

class DateTimeUtils {
  DateTimeUtils._();

  static final minDate = DateTime(1950);

  static final maxDate = DateTime(2100);

  static String? formatDate(String value) {
    try {
      final inputFormat = DateFormat("dd/MM/yyyy");
      final dateTime = inputFormat.parse(value);

      return dateTime.toIso8601String();
    } catch (e) {
      return null;
    }
  }

  static String? formatDateTime(
    DateTime? dateTime, {
    String format = Constant.defaultDateTimeFormat,
  }) {
    if (dateTime == null) return "--";
    final dateFormat = DateFormat(format);
    return dateFormat.format(dateTime);
  }

  static Duration durationFromHoursDouble(double? hours) {
    if (hours == null) return Duration.zero;
    return Duration(milliseconds: (hours * 3600 * 1000).round());
  }

  static DateTime? parseToDateTime(String formatTime) {
    try {
      return DateFormat('dd/MM/yyyy').parseStrict(formatTime);
    } catch (_) {
      return null;
    }
  }

  static String formatterString(String? timeString) {
    try {
      if (timeString == null || timeString.isEmpty) return "";
      return DateFormat(
        Constant.defaultDateFormat,
      ).format(DateTime.parse(timeString));
    } catch (e) {
      return timeString ?? "";
    }
  }
}

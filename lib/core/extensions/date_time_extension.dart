extension DateTimeExtension on DateTime {
  DateTime get startOfDate =>
      copyWith(hour: 0, minute: 0, second: 0, millisecond: 0);

  DateTime get endOfDate => copyWith(hour: 23, minute: 59, second: 59);

  bool isSameDate(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}

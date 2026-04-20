enum StatisticReportType { daily, weekly, monthly }

extension StatisticReportTypeExt on StatisticReportType {
  static const _mapName = {
    StatisticReportType.daily: "daily",
    StatisticReportType.monthly: "monthly",
    StatisticReportType.weekly: "weekly",
  };

  String get name => _mapName[this]!;
}

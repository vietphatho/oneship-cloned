abstract class StatisticReportEvent {
  const StatisticReportEvent();
}

class StatisticReportFetchDailyEvent extends StatisticReportEvent {
  final DateTime date;

  const StatisticReportFetchDailyEvent(this.date);
}

class StatisticReportFetchWeeklyEvent extends StatisticReportEvent {
  final DateTime start;
  final DateTime end;

  const StatisticReportFetchWeeklyEvent({
    required this.start,
    required this.end,
  });
}

class StatisticReportFetchMonthlyEvent extends StatisticReportEvent {
  final DateTime year;

  const StatisticReportFetchMonthlyEvent(this.year);
}

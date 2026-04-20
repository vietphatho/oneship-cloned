import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/consts/income_statistic_report_enum.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_bloc.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/views/daily_statistic_report_view.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/views/monthly_statistic_report_view.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/views/weekly_statistic_report_view.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/widgets/segmented_tab_bar.dart';

class IncomeStatisticReportPage extends StatefulWidget {
  const IncomeStatisticReportPage({super.key});

  @override
  State<IncomeStatisticReportPage> createState() =>
      _IncomeStatisticReportPageState();
}

class _IncomeStatisticReportPageState extends State<IncomeStatisticReportPage>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;
  final StatisticReportBloc _statisticReportBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _controller = TabController(
      length: StatisticReportType.values.length,
      vsync: this,
    );
    _controller.addListener(() {
      setState(() {});
    });
    _statisticReportBloc.init();
  }

  @override
  void dispose() {
    _controller.removeListener(() {});
    _controller.dispose();
    getIt.resetLazySingleton<StatisticReportBloc>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      appBarTitle: "income".tr(),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.mediumSpacing,
            ),
            child: SegmentedTabBar(controller: _controller),
          ),
          Expanded(
            child: TabBarView(
              controller: _controller,
              children: const [
                DailyStatisticReportView(),
                WeeklyStatisticReportView(),
                MonthlyStatisticReportView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_empty_data_widget.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/data/models/response/daily_statistics_report_response.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_bloc.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_state.dart';

class StatisticReportDailyDeliveriedOrdersListView extends StatefulWidget {
  const StatisticReportDailyDeliveriedOrdersListView({super.key});

  @override
  State<StatisticReportDailyDeliveriedOrdersListView> createState() =>
      _StatisticReportDailyDeliveriedOrdersListViewState();
}

class _StatisticReportDailyDeliveriedOrdersListViewState
    extends State<StatisticReportDailyDeliveriedOrdersListView> {
  final StatisticReportBloc _statisticReportBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocBuilder(
      bloc: _statisticReportBloc,
      buildWhen: (_, state) => state is StatisticReportDailyFetchedState,
      builder: (context, state) {
        var data = _statisticReportBloc.dailyReport?.transactions ?? [];

        if (data.isEmpty) {
          return const Center(child: CustomEmptyDataWidget());
        }
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppDimensions.mediumBorderRadius,
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.xSmallSpacing,
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder:
                (context, index) =>
                    _TransactionHistoryRecord(record: data[index]),
            separatorBuilder: (_, index) => const Divider(height: 0),
            itemCount: data.length,
          ),
        );
      },
    );
  }
}

class _TransactionHistoryRecord extends StatelessWidget {
  const _TransactionHistoryRecord({required this.record});

  final DailyTransactionInDay record;

  @override
  Widget build(BuildContext context) {
    final DateFormat dateFormat = DateFormat(Constant.defaultDateTimeFormat);
    var colorScheme = AppTheme.getColorScheme(context);
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.smallSpacing,
        vertical: AppDimensions.xSmallSpacing,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomText(
                  text: record.trackingCode,
                  textStyle: AppTextStyles.bodyMedium,
                  fontWeight: FontWeight.w500,
                  color:
                      isDarkMode ? colorScheme.onSurface : AppColors.neutral4,
                  // color:
                  //     record.enumType == MoneyFlow.moneyIn
                  //         ? AppColors.green
                  //         : AppColors.red500,
                ),
              ),
              AppSpacing.horizontal(AppDimensions.smallSpacing),
              CustomText(
                text:
                    record.amount != null
                        ? StringUtils.formatCurrency(
                          record.amount!,
                          withUnit: true,
                        )
                        : "--",
                textStyle: AppTextStyles.bodyMedium,
                fontWeight: FontWeight.w500,
                color: AppColors.success,
                // color:
                //     record.enumType == MoneyFlow.moneyIn
                //         ? AppColors.green
                //         : AppColors.red500,
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          CustomText(
            text:
                record.completedAt != null
                    ? dateFormat.format(record.completedAt!.toLocal())
                    : "--",
            textStyle: AppTextStyles.bodySmall,
            color: AppColors.neutral6,
          ),
        ],
      ),
    );
  }
}

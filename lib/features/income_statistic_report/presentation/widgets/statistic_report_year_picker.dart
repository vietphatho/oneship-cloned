import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_year_picker.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/bloc/statistic_report_bloc.dart';

class StatisticReportYearPicker extends StatefulWidget {
  const StatisticReportYearPicker({
    super.key,
    this.onYearChanged,
    this.initialDate,
  });

  final void Function(DateTime date)? onYearChanged;
  final DateTime? initialDate;

  @override
  State<StatisticReportYearPicker> createState() =>
      _StatisticReportYearPickerState();
}

class _StatisticReportYearPickerState extends State<StatisticReportYearPicker> {
  late DateTime _current;
  final DateFormat _dateFormat = DateFormat("yyyy");
  final StatisticReportBloc _statisticReportBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _current = widget.initialDate ?? _statisticReportBloc.monthlyViewDate;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        CustomYearPicker.show(
          context: context,
          initialYear: _current.year,
        ).then((date) {
          if (date == null) return;
          setState(() {
            _current = date;
            widget.onYearChanged?.call(_current);
          });
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.neutral9,
          border: Border.all(color: AppColors.neutral8),
          borderRadius: AppDimensions.mediumBorderRadius,
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _current = DateTime(_current.year - 1);
                  widget.onYearChanged?.call(_current);
                });
              },
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.neutral6,
                size: AppDimensions.smallIconSize,
              ),
            ),
            Expanded(
              child: CustomText(
                text: _dateFormat.format(_current),
                textAlign: TextAlign.center,
                textStyle: AppTextStyles.labelMedium,
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _current = DateTime(_current.year + 1);
                  widget.onYearChanged?.call(_current);
                });
              },
              icon: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.neutral6,
                size: AppDimensions.smallIconSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

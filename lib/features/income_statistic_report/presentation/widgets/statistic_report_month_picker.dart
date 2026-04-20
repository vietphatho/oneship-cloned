import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';

class StatisticReportMonthPicker extends StatefulWidget {
  const StatisticReportMonthPicker({
    super.key,
    this.onMonthChanged,
    this.initialDate,
  });

  final void Function(DateTime date)? onMonthChanged;
  final DateTime? initialDate;

  @override
  State<StatisticReportMonthPicker> createState() =>
      _StatisticReportMonthPickerState();
}

class _StatisticReportMonthPickerState
    extends State<StatisticReportMonthPicker> {
  late DateTime _current;
  final DateFormat _dateFormat = DateFormat("MM/yyyy");

  @override
  void initState() {
    super.initState();
    _current = widget.initialDate ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return GestureDetector(
      onTap: () {
        showDatePicker(
          context: context,
          firstDate: DateTimeUtils.minDate,
          lastDate: DateTimeUtils.maxDate,
          initialDatePickerMode: DatePickerMode.year,
          initialEntryMode: DatePickerEntryMode.calendarOnly,
          currentDate: _current,
        ).then((date) {
          if (date == null) return;
          setState(() {
            _current = date;
            widget.onMonthChanged?.call(_current);
          });
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          border: Border.all(color: colorScheme.outline),
          borderRadius: AppDimensions.mediumBorderRadius,
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _current = DateTime(_current.year, _current.month - 1);
                });
                widget.onMonthChanged?.call(_current);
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
                color: colorScheme.onSurface,
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _current = DateTime(_current.year, _current.month + 1);
                });
                widget.onMonthChanged?.call(_current);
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

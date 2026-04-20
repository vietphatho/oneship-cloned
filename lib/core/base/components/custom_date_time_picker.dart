import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';

class CustomDateTimePicker extends StatefulWidget {
  final String? Function(String value)? validator;
  final Function(String value)? onChanged;
  final String? initValue;
  final String? label;
  final String? hintText;
  final String? dateFormat;

  final DateTime? initialDateTime;
  final DateTime? firstDate;
  final DateTime? lastDate;

  final TextEditingController? textEditingController;

  final bool enabled;
  final bool isRequired;

  final AutovalidateMode? validateMode;

  const CustomDateTimePicker({
    super.key,
    this.validator,
    this.hintText,
    this.enabled = true,
    this.textEditingController,
    this.onChanged,
    this.label,
    this.isRequired = false,
    this.validateMode,
    this.initialDateTime,
    this.firstDate,
    this.lastDate,
    this.dateFormat,
    this.initValue,
  });

  @override
  State<CustomDateTimePicker> createState() => _CustomDateTimePickerState();
}

class _CustomDateTimePickerState extends State<CustomDateTimePicker> {
  final _controller = TextEditingController();
  DateTime? result;

  @override
  void initState() {
    _controller.text = widget.initValue ?? "";
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showDatePicker(
          context: context,
          firstDate: widget.firstDate ?? DateTimeUtils.minDate,
          lastDate: widget.lastDate ?? DateTimeUtils.maxDate,
          initialDate: widget.initialDateTime ?? result,
          locale: const Locale('vi', 'VN'),
          fieldHintText: Constant.defaultDateFormat,
          switchToInputEntryModeIcon: const Icon(
            CupertinoIcons.pencil_ellipsis_rectangle,
            color: AppColors.accentColor1,
            size: AppDimensions.largeIconSize,
          ),
          switchToCalendarEntryModeIcon: const Icon(
            CupertinoIcons.calendar,
            color: AppColors.accentColor1,
            size: AppDimensions.largeIconSize,
          ),
          // currentDate: DateTime.now(),
        ).then((dateTime) {
          if (dateTime == null) return;
          result = dateTime;
          _controller.text = DateFormat(
            widget.dateFormat ?? Constant.defaultDateFormat,
          ).format(dateTime);
          widget.onChanged?.call(_controller.text);
        });
      },
      child: AbsorbPointer(
        child: CustomTextField(
          validator: widget.validator,
          isRequired: widget.isRequired,
          lableText: widget.label,
          hintText: widget.hintText,
          textEditingController: _controller,
          suffixIcon: Padding(
            padding: const EdgeInsets.all(AppDimensions.smallSpacing),
            child: SvgPicture.asset("assets/icons/ic_calendar.svg"),
          ),
        ),
      ),
    );
  }
}

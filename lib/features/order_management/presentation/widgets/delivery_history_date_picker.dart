import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_radio_button.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/extensions/date_time_extension.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/order_management/data/models/delivery_history_filter_request.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_state.dart';

class DeliveryHistoryDateFilter extends StatefulWidget {
  const DeliveryHistoryDateFilter({super.key, this.onSelected});

  final void Function({required DateTime start, required DateTime end})?
  onSelected;

  @override
  State<DeliveryHistoryDateFilter> createState() =>
      _DeliveryHistoryDateFilterState();
}

class _DeliveryHistoryDateFilterState extends State<DeliveryHistoryDateFilter> {
  DateTime? _singleDate;
  DateTimeRange? _dateRange;

  final DateTime _lastDate = DateTime.now();
  final DateFormat _dateFormat = DateFormat(Constant.defaultDateFormat);
  final OrderManagementBloc _orderManagementBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _setData(_orderManagementBloc.filter);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderManagementBloc, OrderManagementState>(
      bloc: _orderManagementBloc,
      listener: _handleListener,
      buildWhen: (_, state) => state is OrderManagementFilterChangedState,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "filter_by_date".tr(),
              textStyle: AppTextStyles.titleSmall,
            ),
            AppSpacing.vertical(AppDimensions.smallSpacing),
            CustomRadioButton(
              value: _singleDate != null,
              label: "select_one_date".tr(),
              onChanged: (value) => _selectSingleDate(),
            ),
            if (_singleDate != null) ...[
              AppSpacing.vertical(AppDimensions.smallSpacing),
              _SelectedDateFilterLabel(date: _dateFormat.format(_singleDate!)),
            ],
            AppSpacing.vertical(AppDimensions.smallSpacing),
            CustomRadioButton(
              value: _dateRange != null,
              label: "select_multi_date".tr(),
              onChanged: (value) => _selectDateRange(),
            ),
            if (_dateRange != null) ...[
              AppSpacing.vertical(AppDimensions.smallSpacing),
              _SelectedDateFilterLabel(
                date:
                    "${_dateFormat.format(_dateRange!.start)} - ${_dateFormat.format(_dateRange!.end)}",
              ),
            ],
          ],
        );
      },
    );
  }

  void _handleListener(BuildContext context, OrderManagementState state) {
    if (state is OrderManagementFilterChangedState) {
      _setData(_orderManagementBloc.filter);
    }
  }

  void _setData(DeliveryHistoryFilterRequest? filter) {
    if (filter != null) {
      if (filter.deliveryFrom != null &&
          filter.deliveryTo != null &&
          filter.deliveryFrom!.isSameDate(filter.deliveryTo!)) {
        _singleDate = filter.deliveryFrom!;
      } else if (filter.deliveryFrom != null && filter.deliveryTo != null) {
        _dateRange = DateTimeRange(
          start: filter.deliveryFrom!,
          end: filter.deliveryTo!,
        );
      }
    } else {
      _singleDate = null;
      _dateRange = null;
    }
  }

  void _selectSingleDate() {
    showDatePicker(
      context: context,
      firstDate: DateTimeUtils.minDate,
      lastDate: _lastDate,
      initialDate: _singleDate,
    ).then((date) {
      if (date != null) {
        setState(() {
          _dateRange = null;
          _singleDate = date;
        });
        widget.onSelected?.call(start: date.startOfDate, end: date.endOfDate);
      }
    });
  }

  void _selectDateRange() {
    showDateRangePicker(
      context: context,
      firstDate: DateTimeUtils.minDate,
      lastDate: _lastDate,
      initialDateRange: _dateRange,
    ).then((dateRange) {
      if (dateRange != null) {
        setState(() {
          _singleDate = null;
          _dateRange = dateRange;
        });
        widget.onSelected?.call(start: _dateRange!.start, end: _dateRange!.end);
      }
    });
  }
}

class _SelectedDateFilterLabel extends StatelessWidget {
  const _SelectedDateFilterLabel({required this.date});

  final String date;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(120),
        borderRadius: AppDimensions.largeBorderRadius,
      ),
      padding: AppDimensions.xSmallPaddingAll,
      margin: const EdgeInsets.only(left: AppDimensions.xxLargeSpacing),
      child: CustomText(
        text: date,
        textStyle: AppTextStyles.titleMedium,
        color: AppColors.neutral3,
      ),
    );
  }
}

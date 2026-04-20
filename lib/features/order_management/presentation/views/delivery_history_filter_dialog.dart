import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_dropdown_menu.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';
import 'package:oneship_mobile/features/order_management/data/models/delivery_history_filter_request.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/delivery_history_date_picker.dart';

class DeliveryHistoryFilterDialog {
  static Future<void> show(BuildContext context) {
    return CustomDialog.showCustomDialog(
      context,
      child: const _DeliveryHistoryFilterDialogView(),
    );
  }
}

class _DeliveryHistoryFilterDialogView extends StatefulWidget {
  const _DeliveryHistoryFilterDialogView();

  @override
  State<_DeliveryHistoryFilterDialogView> createState() =>
      _DeliveryHistoryFilterDialogViewState();
}

class _DeliveryHistoryFilterDialogViewState
    extends State<_DeliveryHistoryFilterDialogView> {
  DateTime? _start;
  DateTime? _end;
  OrderStatus? _orderStatus;
  final OrderManagementBloc _orderManagementBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _setData(_orderManagementBloc.filter);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomText(text: "filter".tr(), textStyle: AppTextStyles.titleLarge),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: _onClearFilter,
            child: CustomText(
              text: "clear_filter".tr(),
              textStyle: AppTextStyles.titleMedium,
              color: AppColors.expenseRed,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        AppSpacing.vertical(AppDimensions.smallSpacing),
        DeliveryHistoryDateFilter(
          onSelected: ({required end, required start}) {
            _start = start;
            _end = end;
          },
        ),
        AppSpacing.vertical(AppDimensions.largeSpacing),
        CustomDropdownMenu(
          label: "order_status".tr(),
          hintText: OrderStatus.delivered.name.tr(),
          initialValue: _orderStatus,
          menu:
              OrderStatus.values
                  .map((e) => DropdownMenuEntry(value: e, label: e.name.tr()))
                  .toList(),
          onSelected: (value) {
            _orderStatus = value;
          },
        ),
        AppSpacing.vertical(AppDimensions.largeSpacing),
        Row(
          children: [
            Expanded(
              child: CustomButton.secondaryButton(
                label: "cancel".tr(),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
            AppSpacing.horizontal(AppDimensions.smallSpacing),
            Expanded(
              child: CustomButton.primaryButton(
                label: "filt".tr(),
                onPressed: _onApplyFilter,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _onClearFilter() {
    setState(() {
      _start = null;
      _end = null;
      _orderStatus = null;
      _orderManagementBloc.filtDeliveryHistory(null);
    });
    Navigator.pop(context);
  }

  void _onApplyFilter() {
    Navigator.pop(context);
    final OrderManagementBloc orderManagementBloc = getIt.get();
    orderManagementBloc.filtDeliveryHistory(
      DeliveryHistoryFilterRequest(
        deliveryFrom: _start,
        deliveryTo: _end,
        status: _orderStatus,
      ),
    );
  }

  void _setData(DeliveryHistoryFilterRequest? filter) {
    _start = filter?.deliveryFrom;
    _end = filter?.deliveryTo;
    _orderStatus = filter?.status;
  }
}

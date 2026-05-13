import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/expand_shipment_info.dart';

class NonSequentialDeliveryDialog {
  static Future<void> show(
    BuildContext context, {
    required OrderModel order,
  }) async {
    return CustomDialog.showCustomDialog(
      context,
      child: _NonSequentialDeliveryDialogView(order: order),
    );
  }
}

class _NonSequentialDeliveryDialogView extends StatefulWidget {
  final OrderModel order;

  const _NonSequentialDeliveryDialogView({super.key, required this.order});

  @override
  State<_NonSequentialDeliveryDialogView> createState() =>
      _NonSequentialDeliveryDialogViewState();
}

class _NonSequentialDeliveryDialogViewState
    extends State<_NonSequentialDeliveryDialogView> {
  final DeliveryBloc _deliveryBloc = getIt.get();
  late OrderModel order;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocBuilder<DeliveryBloc, DeliveryState>(
      bloc: _deliveryBloc,
      buildWhen: (_, state) => state is DeliveryViewOrderDetailState,
      builder: (context, state) {
        if (state is! DeliveryViewOrderDetailState) return const SizedBox();
        order = state.order;

        return Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Padding(
                  padding: EdgeInsets.only(left: AppDimensions.mediumSpacing),
                  child: Icon(Icons.close_rounded),
                ),
              ),
            ),
            CustomText(
              text: "order_info".tr(),
              textStyle: AppTextStyles.titleLarge,
              color: colorScheme.onSurface,
            ),
            AppSpacing.vertical(AppDimensions.largeSpacing),
            CustomText(
              text: "pre_deliver".tr(),
              textStyle: AppTextStyles.bodyLarge,
              color: colorScheme.onSurface,
              textAlign: TextAlign.center,
            ),
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text:
                    "\u2022 ${"customer_name".tr()}: ${widget.order.customerName}",
                textStyle: AppTextStyles.bodyLarge,
                color: colorScheme.onSurface,
              ),
            ),
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text: "\u2022 ${"address".tr()}: ${widget.order.fullAddress}",
                textStyle: AppTextStyles.bodyLarge,
                color: colorScheme.onSurface,
              ),
            ),
            AppSpacing.vertical(AppDimensions.largeSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ItemAction(
                  path: ImagePath.iconDirect,
                  text: "redirect".tr(),
                  onPress: _onRouting,
                ),
                ItemAction(
                  path: ImagePath.iconCall,
                  text: "call_phone".tr(),
                  onPress: _onCallPressed,
                ),
                ItemAction(
                  path: ImagePath.iconEssentional,
                  text: "cancel_order".tr(),
                  onPress: _onCancelOrderPressed,
                ),
              ],
            ),
            AppSpacing.vertical(AppDimensions.largeSpacing),
            Row(
              children: [
                Expanded(
                  child: CustomButton.secondaryButton(
                    label: "arrived".tr(),
                    onPressed: _onConfirmArrived,
                  ),
                ),
                AppSpacing.horizontal(AppDimensions.smallSpacing),
                Expanded(
                  child: CustomButton.primaryButton(
                    label: "close".tr(),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _onConfirmArrived() async {
    Navigator.pop(context);
    _deliveryBloc.confirmNonSequentialDelivery(order);
  }

  void _onCallPressed() async {
    String? phoneNumber = order.phone;
    if (phoneNumber != null) {
      NativeService.openDialer(phoneNumber);
      _deliveryBloc.trackCalling(phoneNumber);
    }
  }

  void _onCancelOrderPressed() {
    Navigator.pop(context);
    _deliveryBloc.cancelNonSequentialDelivery(order);
  }

  void _onRouting() {
    Navigator.pop(context);
    _deliveryBloc.drawNonSequentialRouting(order);
  }
}

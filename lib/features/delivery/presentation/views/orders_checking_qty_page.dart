import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/error_code.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/routes/route_observer_page.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/const/package_enum.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/orders_scanning_page.dart';
import 'package:oneship_mobile/features/delivery/presentation/widgets/item_package_card.dart';
import 'package:oneship_mobile/features/delivery/presentation/widgets/order_scanning_button.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_state.dart';

class OrdersCheckingQtyPage extends StatelessWidget {
  const OrdersCheckingQtyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      padding: AppDimensions.mediumPaddingAll,
      appBarTitle: "scan_bill_of_lading_code".tr(),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Expanded(child: _OrdersListView()), _Footer()],
      ),
    );
  }
}

class _OrdersListView extends StatefulWidget {
  const _OrdersListView({super.key});

  @override
  State<_OrdersListView> createState() => _OrdersListViewState();
}

class _OrdersListViewState extends State<_OrdersListView> {
  final OrderScanningBloc _orderScanningBloc = getIt.get();
  final DeliveryBloc _deliveryBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocConsumer<OrderScanningBloc, OrderScanningState>(
      bloc: _orderScanningBloc,
      listener: _handleListener,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: "checked_order_number".tr(),
                  textStyle: AppTextStyles.bodyMedium,
                  color: colorScheme.onSurface,
                ),
                CustomText(
                  text:
                      "${_orderScanningBloc.checkedOrdPkgCount}/${_orderScanningBloc.orders.length}",
                  textStyle: AppTextStyles.bodyMedium,
                  color: colorScheme.onSurface,
                ),
              ],
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            Expanded(
              child: ListView.separated(
                itemBuilder:
                    (context, index) => ItemPackageCard(
                      index: index,
                      order: _orderScanningBloc.orders[index],
                      onValidated: _onOrderValidated,
                      onRemoved: _onOrderRemoved,
                      onAdded: _onOrderAdded,
                    ),
                separatorBuilder:
                    (context, index) =>
                        AppSpacing.vertical(AppDimensions.xSmallSpacing),
                itemCount: _orderScanningBloc.orders.length,
              ),
            ),
          ],
        );
      },
    );
  }

  void _onOrderAdded(String trackingCode) {
    _orderScanningBloc.setPickableOrder(trackingCode, isPickable: true);
  }

  void _onOrderRemoved(String trackingCode) {
    _orderScanningBloc.setPickableOrder(trackingCode, isPickable: false);
  }

  void _onOrderValidated(String value) {
    _orderScanningBloc.validateExistedOrder(value, isManualInput: true);
  }

  void _handleListener(BuildContext context, OrderScanningState state) {
    final name = RouteObserverPage.currentRoute;

    if (state is OrderScanningValidateExistedState) {
      switch (state.resource.state) {
        case Result.error:
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
        default:
      }
    } else if (state is OrderScanningConfirmFullQtyState &&
        name == PathRoutes.singlePackageCheckingPage) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          Navigator.pushNamed(context, PathRoutes.confirmOrderPickup);
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          if (state.resource.errorCode == ErrorCodeEnum.package078.key) {
            Navigator.pushNamed(context, PathRoutes.confirmOrderPickup);
          } else {
            CustomDialog.showErrorDialog(
              context,
              message: state.resource.message,
            );
          }
          break;
      }
    } else if (state is OrderScanningErrorState &&
        name == PathRoutes.singlePackageCheckingPage) {
      CustomDialog.showErrorDialog(context, message: state.message.tr());
    } else if (state is OrderScanningSubmitedRemovalOrdsState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          var pkgId = _deliveryBloc.packageId;
          _orderScanningBloc.fetchOrderPackages(pkgId!);

          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    }
  }
}

class _Footer extends StatefulWidget {
  const _Footer();

  @override
  State<_Footer> createState() => _FooterState();
}

class _FooterState extends State<_Footer> {
  final OrderScanningBloc _orderScanningBloc = getIt.get();
  final DeliveryBloc _deliveryBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder(
      bloc: _orderScanningBloc,
      buildWhen:
          (_, state) =>
              state is OrderScanningSubmitedRemovalOrdsState ||
              state is OrderScanningValidateExistedState,
      builder: (context, state) {
        // ===== CASE 1: chưa scan gì =====
        if (_orderScanningBloc.hasNoOdrScanned) {
          return _scanButton();
        }

        // ===== CASE 2: submit removal =====
        if (state is OrderScanningSubmitedRemovalOrdsState) {
          switch (state.resource.state) {
            case Result.loading:
              return _primaryButton("wait_for_confirm".tr());

            case Result.success:
              bool isApprovedRemoval = state.resource.data ?? false;
              if (isApprovedRemoval) {
                return _primaryButton(
                  "slide_to_confirm_full_qty".tr(),
                  onPressed: _orderScanningBloc.confirmOrderQuantity,
                );
              } else {
                return _scanAndConfirmRow();
              }

            case Result.error:
              return _scanAndConfirmRow();
          }
        }

        // ===== CASE 3: Nhận hàng 1 phần + chờ xác nhận =====
        if (_deliveryBloc.packageStatus == PackageStatus.removeOrdersPending) {
          return _primaryButton("wait_for_confirm".tr());
        }

        // ===== DEFAULT =====
        return _scanAndConfirmRow();
      },
    );
  }

  Widget _primaryButton(String label, {VoidCallback? onPressed}) {
    return CustomButton.primaryButton(label: label, onPressed: onPressed);
  }

  Widget _scanButton() {
    return CustomButton.primaryButton(
      label: "scan".tr(),
      onPressed: _onScanButtonTap,
    );
  }

  Widget _scanAndConfirmRow() {
    return Row(
      children: [
        OrderScanningButton(
          onValidate: _orderScanningBloc.validateExistedOrder,
        ),
        AppSpacing.horizontal(AppDimensions.smallSpacing),
        Expanded(
          child: _primaryButton("confirm".tr(), onPressed: _onConfirmed),
        ),
      ],
    );
  }

  void _onScanButtonTap() {
    Navigator.pushNamed<String>(
      context,
      PathRoutes.ordersScanningPage,
      arguments: {
        OrdersScanningPage.callbackKey: (String scannedValue) {
          return _orderScanningBloc.validateExistedOrder(scannedValue);
        },
      },
    );
  }

  void _onConfirmed() {
    bool isFullQty = _orderScanningBloc.validateQty();
    if (isFullQty) {
      _orderScanningBloc.confirmOrderQuantity();
    } else {
      CustomDialog.showQuestionDialog(
        context,
        message: "confirm_remove_apart_of_pkg".tr(
          args: [
            "${_orderScanningBloc.selectedPickUpOrdsQty}",
            "${_orderScanningBloc.orders.length}",
          ],
        ),
        onPositiveTapped: _orderScanningBloc.submitRemovalOrds,
      );
    }
  }
}

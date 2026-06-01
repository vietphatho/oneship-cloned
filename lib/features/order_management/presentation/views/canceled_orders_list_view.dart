import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_radio_button.dart';
import 'package:oneship_mobile/core/base/components/empty_data_widget.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_state.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/item_canceled_order_card.dart';

class CanceledOrdersListView extends StatefulWidget {
  const CanceledOrdersListView({super.key});

  @override
  State<CanceledOrdersListView> createState() => _CanceledOrdersListViewState();
}

class _CanceledOrdersListViewState extends State<CanceledOrdersListView> {
  final DeliveryBloc _deliveryBloc = getIt<DeliveryBloc>();
  final OrderManagementBloc _orderManagementBloc = getIt<OrderManagementBloc>();

  late List<OrderModel> _orders;
  late List<OrderModel> _selectedOrders;

  bool get _isAllSelected => _orders.length == _selectedOrders.length;

  @override
  void initState() {
    super.initState();
    _orders = _deliveryBloc.canceledOrders;
    _orderManagementBloc.returnedOrders = _orders;
    _selectedOrders = List.from(_orders);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryBloc, DeliveryState>(
      bloc: _deliveryBloc,
      buildWhen: (_, state) => state is GetFailedOrdersHistoryState,
      builder: (context, deliveryState) {
        return BlocConsumer(
          listener: _handleListener,
          bloc: _orderManagementBloc,
          buildWhen: (_, state) => state is OrderManagementReturnedOrdersState,
          builder: (context, state) {
            if (_orders.isEmpty) {
              return const EmptyDataWidget(
                title: "empty_order",
                assetPath: ImagePath.iconPackageOrder,
                message: "empty_order_message",
              );
            }

            return Column(
              children: [
                GestureDetector(
                  onTap: _onSelectedAll,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.xLargeSpacing,
                      vertical: AppDimensions.xSmallSpacing,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: "select_all_orders".tr(),
                          textStyle: AppTextStyles.bodyMedium,
                          color: AppColors.neutral5,
                        ),
                        CustomRadioButton(
                          value: _isAllSelected,
                          onChanged: (value) => _onSelectedAll(),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _orders.length,
                    itemBuilder:
                        (context, index) => ItemCanceledOrderCard(
                          order: _orders[index],
                          isSelected: _selectedOrders.contains(_orders[index]),
                          onChanged:
                              (isSelected) => _onSelected(
                                isSelected: isSelected,
                                order: _orders[index],
                              ),
                        ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.mediumSpacing,
                    ),
                  ),
                ),
                BlocBuilder(
                  bloc: _deliveryBloc,
                  builder: (context, state) {
                    return _Footer(
                      isActive: _selectedOrders.isNotEmpty,
                      isReadyToHub: _deliveryBloc.hubSymbol != null,
                      onViewRoute: _onViewHub,
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _onSelectedAll() {
    setState(() {
      if (_isAllSelected) {
        _selectedOrders.clear();
      } else {
        _selectedOrders
          ..clear()
          ..addAll(_orders);
      }
      _orderManagementBloc.returnedOrders = _selectedOrders;
    });
  }

  void _onSelected({required OrderModel order, required bool isSelected}) {
    setState(() {
      if (isSelected) {
        _selectedOrders.add(order);
      } else {
        _selectedOrders.remove(order);
      }
      _orderManagementBloc.returnedOrders = _selectedOrders;
    });
  }

  void _onViewHub() {
    Future.delayed(Durations.short2).then((_) {
      final HomeBloc homeBloc = getIt<HomeBloc>();
      homeBloc.redirectBottomNavigationView(0);
      if (_orderManagementBloc.selectedHubCoor != null) {
        _deliveryBloc.addHubMarker(_orderManagementBloc.selectedHubCoor!);
      }
    });
  }

  void _handleListener(BuildContext context, OrderManagementState state) {
    if (state is OrderManagementReturnedOrdersState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showSuccessDialog(
            context,
            message: "return_orders_to_hub_successfully".tr(),
            onClosed: _handleAfterReturnOrdersToHub,
            closeText:
                _deliveryBloc.isInNavigationProgress
                    ? "continue_to_deliver"
                    : null,
          );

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

  void _handleAfterReturnOrdersToHub() {
    TspMapController tspMapController = getIt.get();
    tspMapController.clearRoute();
    tspMapController.mapController?.removeSymbol(_deliveryBloc.hubSymbol!);
    _orderManagementBloc.selectedHub = null;
    _deliveryBloc
      ..hubSymbol = null
      ..fetchCanceledOrders();
    setState(() {
      _orders.removeWhere(
        (order) => _selectedOrders.any(
          (selected) => selected.orderId == order.orderId,
        ),
      );
      _selectedOrders = [];
      _orderManagementBloc.returnedOrders = [];
    });

    _deliveryBloc.continueRouteAfterReturnedHub();
  }
}

class _Footer extends StatelessWidget {
  final bool isActive;
  final bool isReadyToHub;
  final Function()? onViewRoute;
  const _Footer({
    this.isActive = false,
    this.isReadyToHub = false,
    this.onViewRoute,
  });

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);
    final OrderManagementBloc orderManagementBloc =
        getIt<OrderManagementBloc>();

    return BlocBuilder<OrderManagementBloc, OrderManagementState>(
      bloc: orderManagementBloc,
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.mediumSpacing,
            vertical: AppDimensions.smallSpacing,
          ),
          child: Column(
            children: [
              if (orderManagementBloc.selectedHub == null) ...[
                CustomButton.secondaryButton(
                  label: "select_hub_to_return_orders".tr(),
                  onPressed:
                      isActive
                          ? () {
                            Navigator.pushNamed(context, PathRoutes.nearbyHubs);
                          }
                          : null,
                ),
              ] else ...[
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, PathRoutes.nearbyHubs);
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: "${"hub_address".tr()}: ",
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.neutral5,
                            ),
                            children: [
                              TextSpan(
                                text: orderManagementBloc.selectedHub?.address,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.edit_location_alt_rounded,
                        color: AppColors.neutral6,
                        size: AppDimensions.mediumIconSize,
                      ),
                    ],
                  ),
                ),
                const Divider(),
                CustomButton.primaryButton(
                  label:
                      isReadyToHub
                          ? "${"return_orders".tr()} (${orderManagementBloc.returnedOrders.length})"
                          : "routing_to_hub".tr(),
                  onPressed:
                      orderManagementBloc.returnedOrders.isEmpty
                          ? null
                          : () {
                            if (isReadyToHub) {
                              final currentLocation =
                                  LocationManager.currentLocation;
                              if (currentLocation != null) {
                                orderManagementBloc.returnOrdersToHub(
                                  currentLocation,
                                );
                              }
                            } else {
                              onViewRoute?.call();
                            }
                          },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

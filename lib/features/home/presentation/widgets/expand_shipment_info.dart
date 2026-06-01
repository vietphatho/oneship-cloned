import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_shipping_status.dart';
import 'package:oneship_mobile/core/constants/configuration_management.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/routes/app_navigator.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/const/package_enum.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_bloc.dart';

class ExpandShipmentInfo extends StatelessWidget {
  final Function() onTap;

  const ExpandShipmentInfo({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final DeliveryBloc _deliveryBloc = getIt();

    return BlocBuilder<DeliveryBloc, DeliveryState>(
      bloc: _deliveryBloc,
      builder: (context, state) {
        switch (_deliveryBloc.navigationType) {
          case NavigationType.returnToHub:
            return _ReturnToHubInfo(onTap: onTap);
          case NavigationType.takeOver:
            return _TakeOverInfo(onTap: onTap);
          default:
            return _DeliveryInfo(onTap: onTap);
        }
      },
    );
  }
}

class ItemAction extends StatelessWidget {
  final bool isEnabled;
  final Function()? onPress;
  final String path;
  final String text;
  const ItemAction({
    super.key,
    this.onPress,
    required this.path,
    required this.text,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Expanded(
      child: CustomAnimatedPressableWidget(
        scale: 0.85,
        onTap: isEnabled ? onPress : null,
        child: Column(
          children: [
            SvgPicture.asset(
              path,
              colorFilter:
                  isEnabled
                      ? const ColorFilter.mode(
                        AppColors.accentColor1,
                        BlendMode.srcIn,
                      )
                      : ColorFilter.mode(theme.disabledColor, BlendMode.srcIn),
              width: AppDimensions.largeIconSize,
            ),
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
            CustomText(
              text: text,
              size: TextSize.text,
              color:
                  isEnabled ? theme.colorScheme.onSurface : theme.disabledColor,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryInfo extends StatefulWidget {
  const _DeliveryInfo({super.key, required this.onTap});

  final Function() onTap;

  @override
  State<_DeliveryInfo> createState() => _DeliveryInfoState();
}

class _DeliveryInfoState extends State<_DeliveryInfo> {
  final DeliveryBloc _deliveryBloc = getIt();
  final OrderScanningBloc _orderScanningBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return InkWell(
      onTap: widget.onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: AppDimensions.smallPaddingAll,
                  decoration: BoxDecoration(
                    borderRadius: AppDimensions.smallBorderRadius,
                    color: colorScheme.surfaceContainerHigh,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.asset(ImagePath.iconBatch),
                      AppSpacing.horizontal(AppDimensions.smallSpacing),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: _deliveryBloc.maskedPackageId,
                            bold: true,
                            size: TextSize.h4,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.horizontal(AppDimensions.mediumSpacing),
              Container(
                padding: AppDimensions.xSmallPaddingAll,
                decoration: BoxDecoration(
                  color: AppColors.grey300,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: AppDimensions.xxxLargeSpacing,
                  color: AppColors.neutral5,
                ),
              ),
            ],
          ),
          const Padding(
            padding: AppDimensions.smallPaddingVertical,
            child: Divider(),
          ),
          CustomShippingStatus(
            status:
                _deliveryBloc.packageStatus.isInPickup
                    ? "receive_order".tr()
                    : "delivery_address".tr(),
            address: _deliveryBloc.getDestinationAddr() ?? "--",
            color: AppColors.green600,
          ),
          if (_deliveryBloc.packageStatus.isInPickup)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSpacing.vertical(AppDimensions.xxLargeSpacing),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ItemAction(
                      path: ImagePath.iconCall,
                      text: "call_phone".tr(),
                      onPress: () async {
                        _onCallPressed(
                          _deliveryBloc.packageResult?.shop?.phone,
                        );
                      },
                    ),
                    ItemAction(
                      path: ImagePath.iconEssentional,
                      text: "drop_pkg".tr(),
                      onPress: _onDropPkg,
                    ),
                  ],
                ),
              ],
            ),
          if (_deliveryBloc.packageStatus.isInDelivery)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSpacing.vertical(AppDimensions.xxLargeSpacing),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ItemAction(
                      // isEnabled: _deliveryBloc.packageStatus.isArrived,
                      path: ImagePath.iconCall,
                      text: "call_phone".tr(),
                      onPress: () async {
                        _onCallPressed(_deliveryBloc.currentOrder?.phone);
                      },
                    ),
                    ItemAction(
                      // isEnabled: _deliveryBloc.packageStatus.isArrived,
                      path: ImagePath.iconEssentional,
                      text: "cancel_order".tr(),
                      onPress: _onCancelOrderPressed,
                    ),
                  ],
                ),
              ],
            ),
          AppSpacing.vertical(AppDimensions.xxLargeSpacing),
          Row(
            children: [
              // if (_deliveryBloc.packageStatus.isInPickup)
              //   GestureDetector(
              //     onTap: () async {
              //       _onCallPressed(_deliveryBloc.packageResult?.shop?.phone);
              //     },
              //     child: Container(
              //       margin: const EdgeInsets.only(
              //         right: AppDimensions.xSmallSpacing,
              //       ),
              //       height: AppDimensions.heightButton,
              //       width: AppDimensions.heightButton,
              //       padding: AppDimensions.smallPaddingAll,
              //       decoration: BoxDecoration(
              //         border: Border.all(color: colorScheme.outline),
              //         borderRadius: AppDimensions.smallBorderRadius,
              //         color: colorScheme.surface,
              //       ),
              //       child: SvgPicture.asset(
              //         ImagePath.iconCall,
              //         colorFilter: ColorFilter.mode(
              //           colorScheme.onSurface,
              //           BlendMode.srcIn,
              //         ),
              //       ),
              //     ),
              //   ),
              Expanded(
                child: CustomButton.primaryButton(
                  onPressed: _onConfirmArrived,
                  label:
                      _deliveryBloc.packageStatus.isArrived
                          ? "continue".tr()
                          : "confirm_arrived".tr(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onCallPressed(String? phoneNumber) async {
    if (phoneNumber == null) return;

    if (ConfigurationManagement.allowShowCustomerPhoneWhenNotArrivedDes) {
      NativeService.openDialer(phoneNumber);
      _deliveryBloc.trackCalling();
    } else {
      if (_deliveryBloc.packageStatus.isArrived) {
        NativeService.openDialer(phoneNumber);
        _deliveryBloc.trackCalling();
      } else if (await LocationManager.hasDistanceArrived()) {
        _deliveryBloc.confirmArrived();
      } else {
        if (!mounted) return;
        CustomDialog.showErrorDialog(
          context,
          message: "warning_not_arrived".tr(),
        );
      }
    }
  }

  void _onCancelOrderPressed() async {
    if (ConfigurationManagement.allowCancelOrderWhenNotArrivedDes) {
      await Navigator.pushNamed(context, PathRoutes.reportErrorOrder);
      widget.onTap.call();
    } else {
      if (_deliveryBloc.packageStatus.isArrived) {
        await Navigator.pushNamed(context, PathRoutes.reportErrorOrder);
        widget.onTap.call();
      } else if (await LocationManager.hasDistanceArrived()) {
        _deliveryBloc.confirmArrived();
      } else {
        if (!mounted) return;
        CustomDialog.showErrorDialog(
          context,
          message: "warning_not_arrived".tr(),
        );
      }
    }
  }

  void _onConfirmArrived() async {
    final status = _deliveryBloc.packageStatus;
    var pkgId = _deliveryBloc.packageId;

    if (status.isArrived) {
      if (status.isInPickup && pkgId != null) {
        _orderScanningBloc.fetchOrderPackages(pkgId);
      } else {
        Navigator.pushNamed(context, PathRoutes.customerSignature);
      }

      widget.onTap.call();
      return;
    }

    _deliveryBloc.confirmArrived();
  }

  void _onDropPkg() {
    CustomDialog.showQuestionDialog(
      context,
      message: "confirm_drop_pkg".tr(),
      onPositiveTapped: _deliveryBloc.dropPkg,
    );
  }
}

class _ReturnToHubInfo extends StatefulWidget {
  const _ReturnToHubInfo({super.key, required this.onTap});

  final Function() onTap;

  @override
  State<_ReturnToHubInfo> createState() => _ReturnToHubInfoState();
}

class _ReturnToHubInfoState extends State<_ReturnToHubInfo> {
  final DeliveryBloc _deliveryBloc = getIt();
  final OrderManagementBloc _orderManagementBloc = getIt.get();
  final TspMapController _tspMapController = getIt.get();

  @override
  Widget build(BuildContext context) {
    OrderManagementBloc _orderManagementBloc = getIt.get();
    var colorScheme = AppTheme.getColorScheme(context);

    return InkWell(
      onTap: widget.onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.circle,
                          color: AppColors.green600,
                          size: 10,
                        ),
                        AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                        CustomText(
                          text: "hub_address".tr(),
                          color: colorScheme.onSurface,
                        ),
                      ],
                    ),
                    AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                    CustomText(
                      text: _orderManagementBloc.selectedHub?.shopName,
                      bold: true,
                    ),
                    AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                    CustomText(text: _orderManagementBloc.selectedHub?.address),
                  ],
                ),
              ),
              AppSpacing.horizontal(AppDimensions.mediumSpacing),
              Container(
                padding: AppDimensions.xSmallPaddingAll,
                decoration: BoxDecoration(
                  color: AppColors.grey300,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: AppDimensions.xxxLargeSpacing,
                  color: AppColors.neutral5,
                ),
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.smallSpacing),
          Row(
            children: [
              const Icon(Icons.circle, color: AppColors.green600, size: 10),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              CustomText(
                text: "${"total_order".tr()}: ",
                color: colorScheme.onSurface,
              ),
              CustomText(
                text: "${_orderManagementBloc.returnedOrders.length}",
                bold: true,
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.smallSpacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.circle,
                          color: AppColors.green600,
                          size: 10,
                        ),
                        AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                        CustomText(
                          text: "${"phone_number".tr()}: ",
                          color: colorScheme.onSurface,
                        ),
                        CustomText(
                          text: _orderManagementBloc.selectedHub?.phone,
                          color: colorScheme.onSurface,
                          bold: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.xxLargeSpacing),
          Row(
            children: [
              Expanded(
                child: CustomButton.secondaryButton(
                  onPressed: _onCancelReturnHub,
                  label: "cancel_return".tr(),
                ),
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              Expanded(
                child: CustomButton.primaryButton(
                  onPressed: _onReturnHub,
                  label: "return_hub".tr(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onReturnHub() {
    final currentLocation = LocationManager.currentLocation;
    if (currentLocation != null &&
        _orderManagementBloc.returnedOrders.isNotEmpty) {
      _orderManagementBloc.returnOrdersToHub(currentLocation);
    } else {
      CustomDialog.showErrorDialog(
        AppNavigator.globalContext,
        message: "please_select_orders_to_return".tr(),
      );
    }
  }

  void _onCancelReturnHub() async {
    if (_deliveryBloc.hubSymbol != null) {
      var hubSymbol = _deliveryBloc.hubSymbol!;
      _tspMapController
        ..clearRoute()
        ..removeSymbol(hubSymbol);
    }
    _deliveryBloc.hubSymbol = null;
    _orderManagementBloc.selectedHub = null;
  }
}

class _TakeOverInfo extends StatelessWidget {
  const _TakeOverInfo({super.key, required this.onTap});

  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    DeliveryBloc deliveryBloc = getIt();

    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.circle,
                      color: AppColors.green600,
                      size: 10,
                    ),
                    AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                    CustomText(text: "receive_order".tr(), bold: true),
                  ],
                ),
                AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                CustomText(text: deliveryBloc.transferedInfo!.displayName),
                AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                CustomText(text: deliveryBloc.transferedInfo!.phone),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                CustomButton.primaryButton(
                  label: "confirm".tr(),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      PathRoutes.confirmTakeOverPage,
                    );
                  },
                ),
              ],
            ),
          ),
          Container(
            padding: AppDimensions.xSmallPaddingAll,
            decoration: BoxDecoration(
              color: AppColors.grey300,
              borderRadius: BorderRadius.circular(100),
            ),
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: AppDimensions.xxxLargeSpacing,
              color: AppColors.neutral5,
            ),
          ),
        ],
      ),
    );
  }
}

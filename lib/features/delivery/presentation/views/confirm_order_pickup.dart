import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/components/app_spacing.dart';
import 'package:oneship_mobile/core/base/components/custom_button.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/services/sound_effect.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/const/package_enum.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/pickup_order_images_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/camera_preview_package.dart';
import 'package:oneship_mobile/features/delivery/presentation/widgets/pickup_order_images_session.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_bloc.dart';

class ConfirmOrderPickup extends StatefulWidget {
  const ConfirmOrderPickup({super.key});

  @override
  State<ConfirmOrderPickup> createState() => _ConfirmOrderPickupState();
}

class _ConfirmOrderPickupState extends State<ConfirmOrderPickup> {
  final PageController _controller = PageController();

  final PickupOrderImagesBloc _pickupOrderImagesBloc = getIt.get();
  final DeliveryBloc _deliveryBloc = getIt.get();
  final OrderScanningBloc _orderScanningBloc = getIt.get();

  @override
  void dispose() {
    _controller.dispose();
    _orderScanningBloc.reset();
    getIt.resetLazySingleton<PickupOrderImagesBloc>();
    // ..resetLazySingleton<OrderScanningBloc>();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String customerName =
        ModalRoute.of(context)?.settings.arguments as String? ?? "";
    int totalAmount =
        _deliveryBloc.packageStatus.isInPickup
            ? _deliveryBloc.currentPackage?.cod ?? 0
            : _deliveryBloc.currentOrder?.collectAmount ?? 0;
    int deliveryFee =
        _deliveryBloc.packageStatus.isInPickup
            ? _deliveryBloc.currentPackage?.shippingFee ?? 0
            : _deliveryBloc.currentOrder?.shippingFee ?? 0;
    var colorScheme = AppTheme.getColorScheme(context);

    return PageView(
      controller: _controller,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        ScreenMain(
          padding: AppDimensions.mediumPaddingAll,
          appBarTitle:
              _deliveryBloc.packageStatus.isInPickup
                  ? "confirm_pickup".tr()
                  : "confirm_delivery".tr(),
          child: SingleChildScrollView(
            child: Container(
              padding: AppDimensions.smallPaddingAll,
              decoration: BoxDecoration(
                borderRadius: AppDimensions.smallBorderRadius,
                border: Border.all(color: colorScheme.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    text: "photo_package".tr(),
                    bold: true,
                    size: TextSize.h4,
                  ),
                  AppSpacing.vertical(AppDimensions.xSmallSpacing),
                  CustomText(text: "photo_package_description".tr()),
                  AppSpacing.vertical(AppDimensions.mediumSpacing),
                  PickupOrderImagesSession(
                    onTakePhotoTapped: () {
                      _controller.animateToPage(
                        1,
                        curve: Curves.easeInOut,
                        duration: Constant.pageViewTransitionDur,
                      );
                    },
                  ),
                  const Divider(height: AppDimensions.xxxLargeSpacing),
                  CustomText(
                    text: "package_info".tr(),
                    bold: true,
                    size: TextSize.h4,
                  ),
                  AppSpacing.vertical(AppDimensions.smallSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(text: "payment_method".tr()),
                      CustomText(text: "cash".tr(), bold: true),
                    ],
                  ),
                  AppSpacing.vertical(AppDimensions.xSmallSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(text: "cod_fee".tr()),
                      CustomText(
                        text: StringUtils.formatCurrency(
                          totalAmount,
                          withUnit: true,
                        ),
                        bold: true,
                      ),
                    ],
                  ),
                  AppSpacing.vertical(AppDimensions.xSmallSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(text: "shipper_receive".tr()),
                      CustomText(
                        text: StringUtils.formatCurrency(
                          deliveryFee,
                          withUnit: true,
                        ),
                        bold: true,
                      ),
                    ],
                  ),
                  AppSpacing.vertical(AppDimensions.mediumSpacing),
                  _ConfirmButton(),
                ],
              ),
            ),
          ),
        ),
        CameraPreviewPackage(
          onBack:
              () => _controller.animateToPage(
                0,
                curve: Curves.easeInOut,
                duration: Constant.pageViewTransitionDur,
              ),
          onResult: (path) {
            _controller.animateToPage(
              0,
              curve: Curves.easeInOut,
              duration: Constant.pageViewTransitionDur,
            );
            var curPosition = LocationManager.currentLocation;
            _pickupOrderImagesBloc.addImg(
              path,
              trackingCode:
                  _deliveryBloc.packageStatus.isInDelivery
                      ? _deliveryBloc.currentOrder?.trackingCode
                      : _deliveryBloc.packageId,
              location: curPosition,
              shopAddress: _deliveryBloc.getDestinationAddr(),
              receiverName: customerName,
            );
          },
        ),
      ],
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final DeliveryBloc deliveryBloc = getIt.get();
    final PickupOrderImagesBloc pickupOrderImagesBloc = getIt.get();

    return BlocListener<DeliveryBloc, DeliveryState>(
      bloc: deliveryBloc,
      listener: _handleListener,
      child: CustomButton.primaryButton(
        label:
            deliveryBloc.packageStatus.isInPickup
                ? "slide_to_confirm_receive_order".tr()
                : "slide_to_confirm_delivery_order".tr(),
        onPressed: () {
          if (pickupOrderImagesBloc.images.isEmpty) {
            deliveryBloc.error("empty_order_imgs_error");
            return;
          }
          deliveryBloc.confirmReceiveOrders(pickupOrderImagesBloc.images);
        },
      ),
    );
  }

  void _handleListener(BuildContext context, DeliveryState state) {
    if (state is DeliveryConfirmReceiveOrdersState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          final SoundEffect soundEffect = getIt.get();
          soundEffect.playCompleted();
          Navigator.pushNamed(context, PathRoutes.confirmPickupSuccess);
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
      }
    }
    if (state is ConfirmCompleteDeliveryState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          Navigator.pushNamed(context, PathRoutes.confirmDeliveryCompleted);
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
      }
    }
    if (state is DeliveryErrorState) {
      CustomDialog.showErrorDialog(context, message: state.message.tr());
    }
  }
}

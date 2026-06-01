import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/components/app_spacing.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/const/package_enum.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';

class CompactShipmentInfo extends StatelessWidget {
  final Function() onTap;
  const CompactShipmentInfo({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    DeliveryBloc deliveryBloc = getIt();

    return BlocBuilder<DeliveryBloc, DeliveryState>(
      bloc: deliveryBloc,
      builder: (context, state) {
        switch (deliveryBloc.navigationType) {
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

class _DeliveryInfo extends StatelessWidget {
  const _DeliveryInfo({super.key, required this.onTap});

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
                    CustomText(
                      text:
                          deliveryBloc.packageStatus.isInPickup
                              ? "receive_order".tr()
                              : "delivery_address".tr(),
                      bold: true,
                    ),
                  ],
                ),
                AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                CustomText(text: deliveryBloc.getDestinationAddr()),
              ],
            ),
          ),
          AppSpacing.horizontal(AppDimensions.smallSpacing),
          Container(
            padding: AppDimensions.xSmallPaddingAll,
            decoration: BoxDecoration(
              color: AppColors.grey300,
              borderRadius: BorderRadius.circular(100),
            ),
            child: const Icon(
              Icons.keyboard_arrow_up_rounded,
              size: AppDimensions.xxxLargeSpacing,
              color: AppColors.neutral5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReturnToHubInfo extends StatelessWidget {
  const _ReturnToHubInfo({super.key, required this.onTap});

  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    OrderManagementBloc _orderManagementBloc = getIt.get();
    var colorScheme = AppTheme.getColorScheme(context);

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
          Container(
            padding: AppDimensions.xSmallPaddingAll,
            decoration: BoxDecoration(
              color: AppColors.grey300,
              borderRadius: BorderRadius.circular(100),
            ),
            child: const Icon(
              Icons.keyboard_arrow_up_rounded,
              size: AppDimensions.xxxLargeSpacing,
              color: AppColors.neutral5,
            ),
          ),
        ],
      ),
    );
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
              Icons.keyboard_arrow_up_rounded,
              size: AppDimensions.xxxLargeSpacing,
              color: AppColors.neutral5,
            ),
          ),
        ],
      ),
    );
  }
}

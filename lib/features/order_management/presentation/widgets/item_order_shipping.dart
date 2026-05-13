import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/order_status_tag.dart';

class ItemOrderShipping extends StatelessWidget {
  const ItemOrderShipping({
    super.key,
    required this.order,
    required this.index,
  });

  final OrderModel order;
  final int index;

  static final _iconSize = AppDimensions.smallIconSize;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.smallSpacing),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.xSmallSpacing,
        vertical: AppDimensions.smallSpacing,
      ),
      decoration: BoxDecoration(
        color: _getBackgroundColor(
          isDarkMode: isDarkMode,
          isCompletedOrder: !order.isNew,
        ),
        border: Border.all(color: colorScheme.outline),
        borderRadius: AppDimensions.mediumBorderRadius,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomText(
                  text: "#${index + 1}.",
                  color: colorScheme.secondary,
                ),
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              OrderStatusTag(status: order.orderStatus),
            ],
          ),
          // AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          Align(
            alignment: Alignment.centerLeft,
            child: CustomText(
              text: "${"order_sequence_num".tr()}: ${order.dailySequence}",
              textStyle: AppTextStyles.bodyMedium,
              color: colorScheme.onSurface,
            ),
          ),
          AppSpacing.vertical(AppDimensions.smallSpacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                ImagePath.iconBatch,
                width: _iconSize,
                colorFilter:
                    isDarkMode
                        ? const ColorFilter.mode(
                          AppColors.accentColor2,
                          BlendMode.srcIn,
                        )
                        : null,
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              Expanded(
                child: CustomText(
                  text: order.trackingCode,
                  textStyle: AppTextStyles.bodyMedium,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          Row(
            children: [
              SvgPicture.asset(
                ImagePath.iconUser,
                width: _iconSize,
                colorFilter:
                    isDarkMode
                        ? const ColorFilter.mode(
                          AppColors.accentColor2,
                          BlendMode.srcIn,
                        )
                        : null,
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              CustomText(
                text: order.customerName,
                textStyle: AppTextStyles.bodyMedium,
                color: colorScheme.onSurface,
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                ImagePath.iconCall,
                width: _iconSize,
                colorFilter:
                    isDarkMode
                        ? const ColorFilter.mode(
                          AppColors.accentColor2,
                          BlendMode.srcIn,
                        )
                        : null,
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              Expanded(
                child: CustomText(
                  text: order.phone,
                  textStyle: AppTextStyles.bodyMedium,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                ImagePath.iconLocatinOrder,
                width: _iconSize,
                colorFilter:
                    isDarkMode
                        ? const ColorFilter.mode(
                          AppColors.accentColor2,
                          BlendMode.srcIn,
                        )
                        : null,
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              Expanded(
                child: CustomText(
                  text: getDestinationAddr(),
                  textStyle: AppTextStyles.bodyMedium,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset(ImagePath.iconCod, width: _iconSize),
                  AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                  CustomText(
                    text: StringUtils.formatCurrency(
                      order.collectAmount ?? 0,
                      withUnit: true,
                    ),
                    bold: true,
                  ),
                ],
              ),
              // if (order.totalAmount != 0)
              //   Container(
              //     padding: AppDimensions.xxSmallPaddingHorizontal,
              //     decoration: const BoxDecoration(
              //       color: AppColors.red500,
              //       borderRadius: AppDimensions.smallBorderRadius,
              //     ),
              //     child: const CustomText(
              //       text: "COD",
              //       color: Colors.white,
              //       textStyle: AppTextStyles.titleSmall,
              //     ),
              //   ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getBackgroundColor({
    required bool isDarkMode,
    required bool isCompletedOrder,
  }) {
    if (isDarkMode) {
      return isCompletedOrder ? AppColors.neutral2 : AppColors.neutral3;
    } else {
      return isCompletedOrder ? AppColors.grey300 : AppColors.grey100;
    }
  }

  String getDestinationAddr() {
    if (order.lastDeliveryStatus == OrderStatus.canceled.enumFromServer) {
      return order.shopFullAddress ?? "--";
    } else {
      return order.fullAddress ?? "";
    }
  }
}

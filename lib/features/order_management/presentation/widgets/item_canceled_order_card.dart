import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_radio_button.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/order_status_tag.dart';

class ItemCanceledOrderCard extends StatelessWidget {
  const ItemCanceledOrderCard({
    super.key,
    required this.order,
    required this.isSelected,
    this.onChanged,
  });

  final OrderModel order;
  final bool isSelected;
  final Function(bool isSelected)? onChanged;

  static final _iconSize = AppDimensions.smallIconSize;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);
    bool isDarkMode = AppTheme.isDarkMode(context);

    return CustomAnimatedPressableWidget(
      onTap: () => onChanged?.call(!isSelected),
      child: Container(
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
              children: [
                OrderStatusTag(status: order.orderStatus),
                AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                CustomRadioButton(value: isSelected, onChanged: onChanged),
              ],
            ),
            AppSpacing.vertical(AppDimensions.smallSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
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
                          text: order.trackingCode ?? "--",
                          textStyle: AppTextStyles.bodyMedium,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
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
                    text: order.fullAddress,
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
                // if (order.totalAmount != null && order.totalAmount! > 0)
                //   Container(
                //     padding: AppDimensions.xxSmallPaddingHorizontal,
                //     decoration: const BoxDecoration(
                //       color: AppColors.neutral5,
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
            // AppSpacing.vertical(AppDimensions.smallSpacing),

            // const Divider(),
            // AppSpacing.vertical(AppDimensions.smallSpacing),
            // GestureDetector(
            //   onTap: () {},
            //   child: Row(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       Expanded(
            //         child: CustomText(
            //           text:
            //               "Dia chi hub: jklajskl;kl;jkl shkjhs sjkjs sjkwa aan nna anananv",
            //           textStyle: AppTextStyles.bodyMedium,
            //         ),
            //       ),
            //       Icon(
            //         Icons.edit_location_alt_rounded,
            //         color: AppColors.neutral6,
            //         size: AppDimensions.smallIconSize,
            //       ),
            //     ],
            //   ),
            // ),
            // AppSpacing.vertical(AppDimensions.xSmallSpacing),
            // CustomButton.primaryButton(
            //   label: "tra hang",
            //   height: AppDimensions.smallHeightButton,
            //   onPressed: () {
            //     Navigator.pushNamed(context, PathRoutes.nearbyHubs);
            //   },
            // ),
          ],
        ),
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
}

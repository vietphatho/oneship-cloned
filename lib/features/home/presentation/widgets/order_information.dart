import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_shipping_status.dart';
import 'package:oneship_mobile/core/constants/configuration_management.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';

class OrderInformation extends StatelessWidget {
  final Function()? onCanceled;
  final Function()? onSelected;
  final AssignedPackage package;
  const OrderInformation({
    super.key,
    this.onCanceled,
    this.onSelected,
    required this.package,
  });

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Column(
      children: [
        if (ConfigurationManagement.incomeVisibility) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text: "shipper_actually_received".tr(),
                textStyle: AppTextStyles.bodyMedium,
                color: AppColors.neutral4,
              ),
              Row(
                children: [
                  SvgPicture.asset(
                    ImagePath.iconMoney2,
                    colorFilter: ColorFilter.mode(
                      colorScheme.secondary,
                      BlendMode.srcIn,
                    ),
                  ),
                  AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                  CustomText(
                    text: StringUtils.formatCurrency(
                      package.shippingFee,
                      withUnit: true,
                    ),
                    color: colorScheme.secondary,
                    textStyle: AppTextStyles.headlineSmall,
                  ),
                ],
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.mediumSpacing),
        ],
        HeaderShipInfo(package: package),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        Row(
          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // CustomText(text: "cash_collected_from_customers".tr()),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.neutral6,
                borderRadius: AppDimensions.smallBorderRadius,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.xSmallSpacing,
                vertical: AppDimensions.xxSmallSpacing,
              ),
              child: const CustomText(
                text: "COD",
                textStyle: AppTextStyles.labelMedium,
                color: Colors.white,
              ),
            ),
            AppSpacing.horizontal(AppDimensions.xSmallSpacing),
            CustomText(
              text: StringUtils.formatCurrency(package.cod, withUnit: true),
              textStyle: AppTextStyles.titleMedium,
              bold: true,
              color: colorScheme.onSurface,
            ),
          ],
        ),
        AppSpacing.vertical(AppDimensions.xSmallSpacing),
        const Divider(),
        RouteAddress(package: package),
        AppSpacing.vertical(AppDimensions.largeSpacing),
        CustomButton.primaryButton(
          onPressed: onSelected,
          label: "receive_package".tr(),
        ),
        const SizedBox(height: 10),
        CustomButton.secondaryButton(
          label: "cancel".tr(),
          onPressed: onCanceled,
        ),
      ],
    );
  }
}

class RouteAddress extends StatelessWidget {
  final AssignedPackage package;

  const RouteAddress({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppSpacing.vertical(AppDimensions.xSmallSpacing),
        CustomShippingStatus(
          color: AppColors.green800,
          status: "receive_order".tr(),
          address: package.shopAddress!,
        ),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        // CustomShippingStatus(
        //   color: AppColors.orange100,
        //   status: "first_delivery_point".tr(),
        //   address: package.firstOrderAddress!,
        // ),
        // AppSpacing.vertical(AppDimensions.mediumSpacing),
        CustomShippingStatus(
          color: AppColors.red500,
          status: "last_delivery_point".tr(),
          address: package.lastOrderAddress!,
        ),
      ],
    );
  }
}

class HeaderShipInfo extends StatelessWidget {
  final AssignedPackage package;
  const HeaderShipInfo({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              ImagePath.iconPackage,
              colorFilter:
                  isDarkMode
                      ? const ColorFilter.mode(
                        AppColors.accentColor1,
                        BlendMode.srcIn,
                      )
                      : null,
            ),
            AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
            CustomText(
              text: "${(package.orderCount)} đơn",
              textStyle: AppTextStyles.titleMedium,
              color: colorScheme.onSurface,
            ),
          ],
        ),
        const CustomText(text: "|", color: AppColors.grey200),
        Row(
          children: [
            SvgPicture.asset(
              ImagePath.iconLocation,
              colorFilter:
                  isDarkMode
                      ? const ColorFilter.mode(
                        AppColors.accentColor1,
                        BlendMode.srcIn,
                      )
                      : null,
            ),
            AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
            CustomText(
              text: FunctionUtils.formatDistance(package.distance),
              textStyle: AppTextStyles.titleMedium,
              color: colorScheme.onSurface,
            ),
          ],
        ),
        const CustomText(text: "|", color: AppColors.grey200),
        Row(
          children: [
            SvgPicture.asset(
              ImagePath.iconClock,
              colorFilter:
                  isDarkMode
                      ? const ColorFilter.mode(
                        AppColors.accentColor1,
                        BlendMode.srcIn,
                      )
                      : null,
            ),
            AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
            CustomText(
              text: FunctionUtils.formatDuration(package.duration),
              textStyle: AppTextStyles.titleMedium,
              color: colorScheme.onSurface,
            ),
          ],
        ),
      ],
    );
  }
}

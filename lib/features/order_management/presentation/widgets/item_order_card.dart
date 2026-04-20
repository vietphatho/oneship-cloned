import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_delivery_history_response.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/order_status_tag.dart';

class ItemOrderCard extends StatelessWidget {
  const ItemOrderCard({super.key, required this.record});

  final DeliveryHistoryRecord record;

  static final _iconSize = AppDimensions.smallIconSize;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.xSmallSpacing,
        vertical: AppDimensions.smallSpacing,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.surface),
        borderRadius: AppDimensions.mediumBorderRadius,
      ),
      child: Column(
        children: [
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
                      color: colorScheme.onSurface,
                    ),
                    AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                    Expanded(
                      child: CustomText(
                        text: record.order?.trackingCode,
                        textStyle: AppTextStyles.bodyMedium,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              OrderStatusTag(status: record.orderStatus),
            ],
          ),
          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                ImagePath.iconUser,
                width: _iconSize,
                color: colorScheme.onSurface,
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              CustomText(
                text: record.recipientName,
                textStyle: AppTextStyles.bodyMedium,
                color: colorScheme.onSurface,
              ),
            ],
          ),
          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                ImagePath.iconLocatinOrder,
                width: _iconSize,
                color: colorScheme.onSurface,
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              Expanded(
                child: CustomText(
                  text: record.order?.address,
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
                  SvgPicture.asset(
                    ImagePath.iconCod,
                    width: _iconSize,
                    color: colorScheme.onSurface,
                  ),
                  AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                  CustomText(
                    text: StringUtils.formatCurrency(
                      record.collectAmount ?? 0,
                      withUnit: true,
                    ),
                    bold: true,
                    color: colorScheme.onSurface,
                  ),
                ],
              ),
              // if (record.codAmount != 0)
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
}

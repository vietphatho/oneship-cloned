import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/tracking_code_input_dialog.dart';

class ItemPackageCard extends StatelessWidget {
  final void Function(String trackingCode)? onValidated;
  final void Function(String trackingCode)? onRemoved;
  final void Function(String trackingCode)? onAdded;

  final int index;
  final OrderPackage order;

  const ItemPackageCard({
    super.key,
    this.onValidated,
    required this.order,
    required this.index,
    this.onRemoved,
    this.onAdded,
  });

  static final DateFormat _dateFormat = DateFormat(
    Constant.defaultDateTimeFormat,
  );

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);
    final DeliveryBloc _bloc = getIt.get();

    return CustomAnimatedPressableWidget(
      onTap: () {
        if (order.scanned == true) {
          if (order.isPickable == true) {
            onRemoved?.call(order.orderId!);
          } else {
            onAdded?.call(order.orderId!);
          }
        } else {
          TrackingCodeInputDialog.show(context).then((trackingCode) {
            if (trackingCode != null) {
              onValidated?.call(trackingCode);
            }
          });
        }
      },
      child: Container(
        padding: AppDimensions.smallPaddingAll,
        decoration: BoxDecoration(
          color:
              order.scanned == true
                  ? order.isPickable == true
                      ? AppColors.success.withAlpha(40)
                      : AppColors.neutral7
                  : colorScheme.surfaceContainerHigh,
          borderRadius: AppDimensions.smallBorderRadius,
          border: Border.all(color: colorScheme.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: "#${index + 1}.",
                  textStyle: AppTextStyles.bodyMedium,
                  color: AppColors.neutral6,
                ),
                if (order.scanned == false) ...[
                  const Icon(
                    CupertinoIcons.pencil_ellipsis_rectangle,
                    color: AppColors.neutral5,
                    size: AppDimensions.mediumIconSize,
                  ),
                ] else if (order.isPickable == true) ...[
                  const Icon(
                    Icons.remove_circle_rounded,
                    color: AppColors.expenseRed,
                    size: AppDimensions.mediumIconSize,
                  ),
                ] else ...[
                  const Icon(
                    Icons.add_circle_rounded,
                    color: AppColors.success,
                    size: AppDimensions.mediumIconSize,
                  ),
                ],
              ],
            ),
            AppSpacing.vertical(AppDimensions.xxSmallSpacing),
            CustomText(
              text: "${"ord".tr()}: ${order.dailySequence}",
              textStyle: AppTextStyles.bodyMedium,
              color: AppColors.neutral6,
            ),
            AppSpacing.vertical(AppDimensions.xxSmallSpacing),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      ImagePath.iconBarcode,
                      width: AppDimensions.smallIconSize,
                      colorFilter: const ColorFilter.mode(
                        AppColors.neutral5,
                        BlendMode.srcIn,
                      ),
                    ),
                    AppSpacing.horizontal(AppDimensions.smallSpacing),
                    CustomText(
                      text: order.trackingCode,
                      size: TextSize.text,
                      textStyle: AppTextStyles.bodyLarge,
                      color: colorScheme.onSurface,
                      bold: true,
                    ),
                  ],
                ),
              ],
            ),
            if (order.scanned == true) ...[
              const Divider(color: Colors.white),
              Row(
                children: [
                  CustomText(
                    text: "${"updated".tr()}: ",
                    textStyle: AppTextStyles.bodySmall,
                    color: AppColors.neutral5,
                  ),
                  CustomText(
                    text: _dateFormat.format(
                      order.scannedAt?.toLocal() ?? DateTime.now(),
                    ),
                    textStyle: AppTextStyles.bodySmall,
                    color: AppColors.neutral5,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

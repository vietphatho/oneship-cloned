import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_history_response.dart';

class TransactionHistoryItem extends StatelessWidget {
  const TransactionHistoryItem({super.key, required this.record, this.onTap});

  final TransactionHistoryRecord record;
  final void Function(String transactionId)? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap?.call(record.id!);
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.xxSmallSpacing,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: record.transactionBrief,
                    textStyle: AppTextStyles.bodyMedium,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.getColorScheme(context).onSurface,
                    // color: record.enumType.highlighColor,
                    overflow: TextOverflow.ellipsis,
                    maxLine: 2,
                  ),
                  AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                  CustomText(
                    text: DateTimeUtils.formatDateTime(
                      record.createdAt?.toLocal(),
                    ),
                    textStyle: AppTextStyles.bodySmall,
                    color: AppColors.neutral6,
                  ),
                  AppSpacing.vertical(AppDimensions.xSmallSpacing),
                  if (record.transactionType != null)
                    _TransactionTypeTag(
                      type: record.transactionType!,
                      source:
                          record.source == TransactionSource.shippingFee.beValue
                              ? TransactionSource.shippingFee
                              : null,
                    ),
                ],
              ),
            ),
            AppSpacing.horizontal(AppDimensions.xSmallSpacing),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomText(
                  text: record.amountInText,
                  textStyle: AppTextStyles.bodyLarge,
                  fontWeight: FontWeight.w500,
                  color: record.amountDirection.highlighColor,
                ),
                CustomText(
                  text: "${"balance".tr()}: ${record.balanceAfterInText}",
                  textStyle: AppTextStyles.bodySmall,
                  color: AppColors.neutral6,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTypeTag extends StatelessWidget {
  const _TransactionTypeTag({required this.type, this.source});

  final TransactionType type;
  final TransactionSource? source;

  String get transactionTypeName {
    if (type == TransactionType.deposit &&
        source == TransactionSource.shippingFee) {
      return "shipping_fee_2".tr();
    }
    return type.typeName.tr();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppDimensions.largeBorderRadius,
        color: type.backgroundColor.withAlpha(25),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.xxxSmallSpacing,
        horizontal: AppDimensions.xSmallSpacing,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(type.iconPath, width: AppDimensions.xSmallIconSize),
          AppSpacing.horizontal(AppDimensions.xSmallSpacing),
          CustomText(
            text: transactionTypeName,
            textStyle: AppTextStyles.bodySmall,
            color: AppColors.neutral3,
          ),
        ],
      ),
    );
  }
}

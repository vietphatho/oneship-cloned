import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

class OrderStatusTag extends StatelessWidget {
  const OrderStatusTag({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.xSmallSpacing,
        vertical: AppDimensions.xxSmallSpacing,
      ),
      decoration: BoxDecoration(
        borderRadius: AppDimensions.largeBorderRadius,
        color: status.backgroundColor,
      ),
      child: Row(
        children: [
          CustomText(
            text: status.name.tr(),
            color: status.color,
            textStyle: AppTextStyles.bodySmall,
          ),
          AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
          Icon(
            status.icon,
            color: status.color,
            size: AppDimensions.xSmallIconSize,
          ),
        ],
      ),
    );
  }
}

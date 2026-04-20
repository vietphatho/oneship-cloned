import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/order_information.dart';

class CombineOrderInfo extends StatelessWidget {
  final Function()? onNavigate;
  final Function()? onArrived;
  final AssignedPackage package;
  const CombineOrderInfo({
    super.key,
    required this.package,
    this.onNavigate,
    this.onArrived,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HeaderShipInfo(package: package),
        AppSpacing.vertical(AppDimensions.smallSpacing),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(text: "shipper_actually_received".tr()),
            CustomText(
              text: "${StringUtils.formatCurrency(package.shippingFee)} VNĐ",
              bold: true,
              color: AppColors.appColor,
              size: TextSize.h4,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(text: "cash_collected_from_customers".tr()),
            CustomText(text: "${StringUtils.formatCurrency(package.cod)} VNĐ"),
          ],
        ),
        AppSpacing.vertical(AppDimensions.xSmallSpacing),
        const Divider(color: AppColors.grey200),
        RouteAddress(package: package),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        CustomButton.primaryButton(
          onPressed: () {
            Navigator.pop(context);
            onNavigate?.call();
          },
          label: "navigate_to_shop".tr(),
        ),
        const SizedBox(height: 10),
        CustomButton.secondaryButton(
          label: "hidden".tr(),
          onPressed: () {
            Navigator.pop(context);
            onArrived?.call();
          },
        ),
      ],
    );
  }
}

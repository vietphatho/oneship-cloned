import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';

class TotalIncomeCard extends StatelessWidget {
  const TotalIncomeCard({super.key, required this.amount});

  final num amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      decoration: BoxDecoration(
        // color: AppColors.appColor,
        borderRadius: AppDimensions.mediumBorderRadius,
        gradient: LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            AppColors.orange,
            Color.alphaBlend(Colors.white.withAlpha(50), AppColors.appColor),
          ],
        ),
      ),
      padding: AppDimensions.smallPaddingAll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: "total_income".tr(),
            textStyle: AppTextStyles.bodyLarge,
            color: Colors.white,
          ),
          CustomText(
            text: StringUtils.formatCurrency(amount, withUnit: true),
            textStyle: AppTextStyles.titleLarge,
            bold: true,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

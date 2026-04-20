import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_bottom_sheet.dart';

class ScanBankCardBottomSheet {
  static Future<void> show(BuildContext context) {
    return CustomBottomSheet.show(
      context,
      padding: AppDimensions.mediumPaddingHorizontal,
      child: Column(
        children: [
          SvgPicture.asset("assets/icons/ic_shipper.svg"),
          AppSpacing.vertical(AppDimensions.mediumSpacing),
          CustomText(
            text: "scan_to_input_bank_acc_title".tr(),
            textStyle: AppTextStyles.titleLarge,
            textAlign: TextAlign.center,
          ),
          AppSpacing.vertical(AppDimensions.mediumSpacing),
          CustomText(
            text: "scan_to_input_bank_acc_des".tr(),
            textStyle: AppTextStyles.bodyLarge,
            color: AppColors.neutral4,
            textAlign: TextAlign.center,
          ),
          AppSpacing.vertical(AppDimensions.mediumSpacing),
          CustomButton.primaryButton(label: "scan_card".tr(), onPressed: () {}),
          AppSpacing.vertical(AppDimensions.mediumSpacing),
          CustomButton.secondaryButton(
            label: "input_manual".tr(),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          AppSpacing.vertical(AppDimensions.largeSpacing),
        ],
      ),
    );
  }
}

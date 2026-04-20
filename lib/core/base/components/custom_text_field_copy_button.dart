import 'package:oneship_mobile/core/base/base_import_components.dart';

class CustomTextFieldCopyButton extends StatelessWidget {
  const CustomTextFieldCopyButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {},
      visualDensity: VisualDensity.compact,
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomText(text: "copy".tr(), color: AppColors.appColor),
          AppSpacing.horizontal(AppDimensions.xSmallSpacing),
          const Icon(Icons.copy, color: AppColors.appColor),
        ],
      ),
    );
  }
}

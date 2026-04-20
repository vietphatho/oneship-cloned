import 'package:oneship_mobile/core/base/base_import_components.dart';

class CustomEmptyDataWidget extends StatelessWidget {
  const CustomEmptyDataWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppDimensions.mediumPaddingAll,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            "assets/images/empty_list.png",
            color: AppColors.neutral8,
            width: MediaQuery.of(context).size.width * 0.18,
          ),
          AppSpacing.vertical(AppDimensions.mediumSpacing),
          Align(
            alignment: Alignment.center,
            child: CustomText(
              text: "empty_list".tr(),
              textStyle: AppTextStyles.bodyMedium,
              color: AppColors.neutral7,
            ),
          ),
          AppSpacing.vertical(AppDimensions.smallSpacing),
        ],
      ),
    );
  }
}

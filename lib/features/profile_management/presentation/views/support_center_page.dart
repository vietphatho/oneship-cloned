import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';

class SupportCenterPage extends StatefulWidget {
  const SupportCenterPage({super.key});

  @override
  State<SupportCenterPage> createState() => _SupportCenterPageState();
}

class _SupportCenterPageState extends State<SupportCenterPage> {
  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      appBarTitle: "help_desk".tr(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.mediumSpacing,
        vertical: AppDimensions.largeSpacing,
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: AppDimensions.mediumBorderRadius,
              border: Border.all(color: AppColors.neutral8),
            ),
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.mediumSpacing,
              horizontal: AppDimensions.mediumSpacing,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: "send_request_to_support_center".tr(),
                  textStyle: AppTextStyles.titleMedium,
                  bold: true,
                ),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.smallSpacing,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomText(text: "account_info_and_app".tr()),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: AppDimensions.xSmallIconSize,
                        color: AppColors.neutral6,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

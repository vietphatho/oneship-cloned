import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';

class AppVersionWidget extends StatelessWidget {
  const AppVersionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    String env = dotenv.env[Constant.envKey] ?? "";
    String versionName = dotenv.env[Constant.versionNameKey] ?? "";

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.center,
        child: Padding(
          padding: AppDimensions.largePaddingAll,
          child: Column(
            children: [
              CustomText(
                text: "${"version".tr()}: $versionName - $env",
                textStyle: AppTextStyles.bodyMedium,
                color: AppColors.neutral7,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

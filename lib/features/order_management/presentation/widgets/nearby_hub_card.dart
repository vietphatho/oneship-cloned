import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_radio_button.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_nearby_hubs_response.dart';

class NearbyHubCard extends StatelessWidget {
  const NearbyHubCard({
    super.key,
    required this.hub,
    this.onTap,
    this.isSelected = false,
  });

  final NearbyHub hub;
  final bool isSelected;
  final void Function(NearbyHub hub)? onTap;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return CustomAnimatedPressableWidget(
      onTap: () => onTap?.call(hub),
      child: CustomCard(
        padding: AppDimensions.smallPaddingAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: CustomText(
                    text: hub.shopName,
                    textStyle: AppTextStyles.titleMedium,
                    color: colorScheme.onSurface,
                  ),
                ),
                CustomRadioButton(value: isSelected),
              ],
            ),
            AppSpacing.vertical(AppDimensions.xxSmallSpacing),
            _buildFieldInfo(
              context,
              iconPath: ImagePath.iconCall,
              info: hub.phone,
            ),
            _buildFieldInfo(
              context,
              iconPath: ImagePath.iconLocatinOrder,
              info: hub.address,
            ),
            _buildFieldInfo(
              context,
              iconPath: ImagePath.iconPickupTrunk,
              info: "${hub.distance?.toString()} ${Constant.distanceUnit}",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldInfo(
    BuildContext context, {
    required String iconPath,
    required String? info,
  }) {
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.xxxSmallSpacing,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            iconPath,
            width: AppDimensions.smallIconSize,
            colorFilter: const ColorFilter.mode(
              AppColors.neutral5,
              BlendMode.srcIn,
            ),
          ),
          AppSpacing.horizontal(AppDimensions.smallSpacing),
          Expanded(
            child: CustomText(
              text: info ?? "--",
              textStyle: AppTextStyles.bodyLarge,
              color: isDarkMode ? AppColors.neutral6 : AppColors.neutral3,
            ),
          ),
        ],
      ),
    );
  }
}

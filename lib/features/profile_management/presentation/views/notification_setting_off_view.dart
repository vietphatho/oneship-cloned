import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/data/models/notification_setting_type.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';

class NotificationSettingOffView extends StatelessWidget {
  const NotificationSettingOffView({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileManagementBloc profileManagementBloc = getIt.get();

    List<NotificationSettingType> notificationSettings =
        profileManagementBloc.notificationSettings;

    return Container(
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
            text: "notification_remind".tr(),
            textStyle: AppTextStyles.titleMedium,
            color: AppColors.neutral1,
          ),
          AppSpacing.vertical(AppDimensions.largeSpacing),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder:
                (context, index) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      notificationSettings[index].icon!,
                      width: AppDimensions.mediumIconSize,
                      height: AppDimensions.mediumIconSize,
                    ),
                    AppSpacing.horizontal(AppDimensions.smallSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: notificationSettings[index].title!.tr(),
                            textStyle: AppTextStyles.bodyMedium,
                            bold: true,
                          ),
                          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                          CustomText(
                            text: notificationSettings[index].description!.tr(),
                            textStyle: AppTextStyles.bodyMedium,
                            color: AppColors.neutral3,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            separatorBuilder: (context, index) => const Divider(),
            itemCount: notificationSettings.length,
          ),
        ],
      ),
    );
  }
}

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/data/models/notification_setting_group.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/notification_setting_detail_item.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/profile_management_header.dart';

class NotificationSettingOnView extends StatelessWidget {
  const NotificationSettingOnView({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileManagementBloc profileManagementBloc = getIt.get();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ProfileManagementHeader(),
        AppSpacing.vertical(AppDimensions.largeSpacing),
        ...profileManagementBloc.notificationSettingGroup.map(
          (groupNoti) => Column(
            children: [
              GroupNotification(groupNoti: groupNoti),
              AppSpacing.vertical(AppDimensions.largeSpacing),
            ],
          ),
        ),
      ],
    );
  }
}

class GroupNotification extends StatelessWidget {
  const GroupNotification({super.key, required this.groupNoti});

  final NotificationSettingGroup groupNoti;

  @override
  Widget build(BuildContext context) {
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
        children:
            groupNoti.data
                ?.map(
                  (e) => NotificationSettingDetailItem(notiSettingDetail: e),
                )
                .toList() ??
            [],
      ),
    );
  }
}

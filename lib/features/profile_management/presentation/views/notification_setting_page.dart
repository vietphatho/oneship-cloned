import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_state.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/notification_setting_off_view.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/notification_setting_on_view.dart';

class NotificationSettingPage extends StatefulWidget {
  const NotificationSettingPage({super.key});

  @override
  State<NotificationSettingPage> createState() =>
      _NotificationSettingPageState();
}

class _NotificationSettingPageState extends State<NotificationSettingPage> {
  final ProfileManagementBloc _profileManagementBloc = getIt.get();
  final UserManager _user = getIt.get();

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      appBarTitle: "notification_setting".tr(),
      padding: AppDimensions.mediumPaddingHorizontal,
      child: BlocBuilder<ProfileManagementBloc, ProfileManagementState>(
        bloc: _profileManagementBloc,
        builder: (context, state) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AppSpacing.vertical(AppDimensions.largeSpacing),
                      const Hero(
                        tag: Constant.profileAvatarHeroKey,
                        child: CustomAvatar(
                          size: AppDimensions.defaultAvatarRadius * 1.8,
                        ),
                      ),
                      AppSpacing.vertical(AppDimensions.smallSpacing),
                      CustomText(
                        text:
                            "${"hello".tr()} ${FunctionUtils.formatLastName(_user.currentUser?.userNicename) ?? _user.currentUser?.userLogin}",
                        textStyle: AppTextStyles.titleMedium,
                        bold: true,
                      ),
                      AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
                      if (_profileManagementBloc.isEnableNotification) ...[
                        NotificationSettingOnView(),
                      ] else ...[
                        NotificationSettingOffView(),
                      ],
                    ],
                  ),
                ),
              ),
              if (!_profileManagementBloc.isEnableNotification)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.largeSpacing,
                  ),
                  child: CustomButton.primaryButton(
                    label: "turn_on_notification".tr(),
                    onPressed: () {},
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

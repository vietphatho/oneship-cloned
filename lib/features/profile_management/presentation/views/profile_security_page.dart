import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/data/consts/profile_management_consts.dart';
import 'package:oneship_mobile/features/profile_management/data/models/profile_security_module.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/profile_management_header.dart';

class ProfileSecurityPage extends StatefulWidget {
  const ProfileSecurityPage({super.key});

  @override
  State<ProfileSecurityPage> createState() => _ProfileSecurityPageState();
}

class _ProfileSecurityPageState extends State<ProfileSecurityPage> {
  final ProfileManagementBloc _profileManagementBloc = getIt.get();
  final UserManager _user = getIt.get();

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      appBarTitle: "security".tr(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.mediumSpacing,
      ),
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
              text: "${"hello".tr()}, ${_user.currentUser?.userLogin}",
              textStyle: AppTextStyles.titleMedium,
              bold: true,
            ),
            AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
            ..._profileManagementBloc.profileSecurityModules.map(
              (e) => Column(
                children: [
                  _ProfileSecuritySession(module: e),
                  AppSpacing.vertical(AppDimensions.mediumSpacing),
                ],
              ),
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            const ProfileManagementHeader(),
            AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
          ],
        ),
      ),
    );
  }
}

class _ProfileSecuritySession extends StatelessWidget {
  const _ProfileSecuritySession({required this.module});

  final ProfileSecurityModule module;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppDimensions.mediumBorderRadius,
        border: Border.all(color: AppColors.neutral8),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.mediumSpacing,
        // horizontal: AppDimensions.mediumSpacing,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.mediumSpacing,
            ),
            child: CustomText(
              text: module.titleKey?.tr(),
              bold: true,
              textStyle: AppTextStyles.titleMedium,
            ),
          ),
          AppSpacing.vertical(AppDimensions.smallSpacing),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder:
                (context, index) =>
                    _ProfileSecuritySubModuleItem(item: module.data![index]),
            separatorBuilder:
                (_, index) => const Divider(
                  height: 0,
                  indent: AppDimensions.mediumSpacing,
                  endIndent: AppDimensions.mediumSpacing,
                ),
            itemCount: module.data?.length ?? 0,
          ),
        ],
      ),
    );
  }
}

class _ProfileSecuritySubModuleItem extends StatelessWidget {
  const _ProfileSecuritySubModuleItem({required this.item});

  final ProfileSecuritySubModule item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        await Future.delayed(Constant.defaultDelayOnTap);
        if (!context.mounted) return;
        switch (item.id) {
          case ProfileManagementConsts.changePasswordId:
            Navigator.pushNamed(context, PathRoutes.changePasswordPage);
            break;
          case ProfileManagementConsts.secondPwId:
            // CustomDialog.showQuestionDialog(
            //   context,
            //   message: "send_otp_to_create_second_pw".tr(),
            //   onPositiveTapped: () {
            //     Navigator.pushNamed(context, PathRoutes.createSecondPasswordPage);
            //   },
            // );
            Navigator.pushNamed(context, PathRoutes.createSecondPasswordPage);
            break;
          case ProfileManagementConsts.changeSecondPwId:
            // CustomDialog.showQuestionDialog(
            //   context,
            //   message: "send_otp_to_change_second_pw".tr(),
            //   onPositiveTapped: () {
            //     Navigator.pushNamed(context, PathRoutes.changeSecondPasswordPage);
            //   },
            // );
            Navigator.pushNamed(context, PathRoutes.changeSecondPasswordPage);
            break;
          default:
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.mediumSpacing,
          vertical: AppDimensions.smallSpacing,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: item.titleKey?.tr(),
                    textStyle: AppTextStyles.labelLarge,
                  ),
                  AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                  CustomText(
                    text: item.descriptionKey?.tr(),
                    textStyle: AppTextStyles.bodyMedium,
                    color: AppColors.neutral4,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.neutral5),
          ],
        ),
      ),
    );
  }
}

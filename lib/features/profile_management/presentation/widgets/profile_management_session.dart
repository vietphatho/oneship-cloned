import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/data/consts/profile_management_consts.dart';
import 'package:oneship_mobile/features/profile_management/data/models/profile_management_module.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/questions_page.dart';

class ProfileManagementSession extends StatelessWidget {
  const ProfileManagementSession({super.key, required this.module});

  final ProfileManagementModule module;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.getColorScheme(context).outline),
        borderRadius: AppDimensions.mediumBorderRadius,
      ),
      padding: AppDimensions.smallPaddingVertical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.smallSpacing,
            ),
            child: CustomText(
              text: module.title?.tr() ?? "--",
              textStyle: AppTextStyles.titleMedium,
              color: AppTheme.getColorScheme(context).onSurface,
            ),
          ),
          AppSpacing.vertical(AppDimensions.smallSpacing),
          Column(
            children: List.generate(
              module.subModules!.length,
              (index) => Column(
                children: [
                  _ProfileManagementSubModuleWidget(
                    subModule: module.subModules![index],
                  ),
                  if (index != module.subModules!.length - 1)
                    const Divider(
                      height: 0,
                      indent: AppDimensions.smallSpacing,
                      endIndent: AppDimensions.smallSpacing,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileManagementSubModuleWidget extends StatelessWidget {
  const _ProfileManagementSubModuleWidget({required this.subModule});

  final ProfileManagementSubModule subModule;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final ProfileManagementBloc profileManagementBloc = getIt.get();
        await Future.delayed(Constant.defaultDelayOnTap);
        if (!context.mounted) return;
        switch (subModule.id) {
          case ProfileManagementConsts.personalInfoId:
            _handleProfileInfoTapped(context);
            break;
          case ProfileManagementConsts.notificationSettingId:
            Navigator.pushNamed(context, PathRoutes.notificationSettingPage);
            break;
          case ProfileManagementConsts.securityId:
            Navigator.pushNamed(context, PathRoutes.profileSecurityPage);
            break;
          case ProfileManagementConsts.questionsId:
            Navigator.pushNamed(
              context,
              PathRoutes.questionsPage,
              arguments: {QuestionsPage.blocKey: profileManagementBloc},
            );
            break;
          case ProfileManagementConsts.helpDeskId:
            Navigator.pushNamed(context, PathRoutes.supportCenterPage);
            break;
          default:
          // Handle other cases or do nothing
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.smallSpacing,
          horizontal: AppDimensions.smallSpacing,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  CustomText(
                    text: subModule.title?.tr(),
                    textStyle: AppTextStyles.bodyLarge,
                    color: AppTheme.getColorScheme(context).onSurface,
                  ),
                  if (subModule.isCompleted == false) ...[
                    AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                    Icon(
                      CupertinoIcons.lock_fill,
                      size: AppDimensions.xSmallIconSize,
                      color: AppTheme.getColorScheme(context).onSurface,
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.neutral6,
              size: AppDimensions.xSmallIconSize,
            ),
          ],
        ),
      ),
    );
  }

  void _handleProfileInfoTapped(BuildContext context) {
    final userManager = getIt<UserManager>();
    final profileDocuments = userManager.documentResult;
    final userStatus = userManager.currentUser?.userStatus;

    if (profileDocuments == null) {
      Navigator.pushNamed(context, PathRoutes.profileInfoPage);
      return;
    }

    if (!profileDocuments.isFull) {
      CustomDialog.showQuestionDialog(
        context,
        title: "lack_of_information",
        message: "provide_information_description".tr(),
        positiveButtonText: "provide_information",
        negativeButtonText: "skip",
        onPositiveTapped: () {
          if (!profileDocuments.hasNationalId &&
              !profileDocuments.hasDrivingLicense) {
            Navigator.pushNamed(context, PathRoutes.personalInformation);
          } else if (!profileDocuments.hasNationalId) {
            Navigator.pushNamed(context, PathRoutes.updateIDCard);
          } else if (!profileDocuments.hasDrivingLicense) {
            Navigator.pushNamed(context, PathRoutes.updateLicenseDriver);
          } else if (!profileDocuments.hasUserRelationship) {
            Navigator.pushNamed(context, PathRoutes.contactInformation);
          } else if (!profileDocuments.hasPaymentCard) {
            Navigator.pushNamed(context, PathRoutes.updateBankAccount);
          }
        },
      );
      return;
    }

    if (userStatus != UserStatus.ACTIVE) {
      CustomDialog.showErrorDialog(
        context,
        title: "account_pending",
        message: "account_pending_description",
      );
      return;
    }

    Navigator.pushNamed(context, PathRoutes.profileInfoPage);
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_state.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/profile_management_header.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/profile_management_session.dart';

class ProfileManagementPage extends StatefulWidget {
  const ProfileManagementPage({super.key});

  @override
  State<ProfileManagementPage> createState() => _ProfileManagementPageState();
}

class _ProfileManagementPageState extends State<ProfileManagementPage> {
  late ProfileManagementBloc _profileManagementBloc;
  final UserManager _user = getIt.get();

  @override
  void initState() {
    super.initState();
    _profileManagementBloc = getIt.get();
    _profileManagementBloc.init();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      safeBottom: false,
      appBarTitle: "profile_management_title".tr(),
      isBack: false,
      padding: AppDimensions.mediumPaddingHorizontal,
      child: BlocBuilder<ProfileManagementBloc, ProfileManagementState>(
        bloc: _profileManagementBloc,
        buildWhen: (_, state) => state is ProfileManagementInittedState,
        builder: (context, state) {
          return SingleChildScrollView(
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
                  color: AppTheme.getColorScheme(context).onSurface,
                ),
                AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
                const ProfileManagementHeader(),
                AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
                ..._profileManagementBloc.profileManagementModules.map(
                  (module) => Column(
                    children: [
                      ProfileManagementSession(module: module),
                      AppSpacing.vertical(AppDimensions.mediumSpacing),
                    ],
                  ),
                ),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                const _LogOutButton(),
                AppSpacing.vertical(AppDimensions.largeSpacing),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LogOutButton extends StatelessWidget {
  const _LogOutButton();

  @override
  Widget build(BuildContext context) {
    final AuthBloc authBloc = getIt.get();

    return BlocListener(
      bloc: authBloc,
      listenWhen: (previous, current) => current is AuthLogOutState,
      listener: _handleListener,
      child: CustomButton.primaryButton(
        label: "log_out".tr(),
        onPressed: () {
          CustomDialog.showQuestionDialog(
            context,
            message: "log_out_confirm".tr(),
            title: "log_out",
            onPositiveTapped: authBloc.logOut,
          );
        },
      ),
    );
  }

  void _handleListener(BuildContext context, AuthState state) {
    if (state is AuthLogOutState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          FunctionUtils.handleAfterLogOut();
          CustomDialog.hideLoadingDialog(context);
          Navigator.pushNamedAndRemoveUntil(
            context,
            PathRoutes.loginPage,
            (_) => false,
          );
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    }
  }
}

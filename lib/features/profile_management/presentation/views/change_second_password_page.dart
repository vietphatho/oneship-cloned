import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_state.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/change_second_password_input_form_view.dart';

class ChangeSecondPasswordPage extends StatefulWidget {
  const ChangeSecondPasswordPage({super.key});

  @override
  State<ChangeSecondPasswordPage> createState() =>
      _ChangeSecondPasswordPageState();
}

class _ChangeSecondPasswordPageState extends State<ChangeSecondPasswordPage> {
  final PageController _pageController = PageController();

  final PasswordManagementBloc _pwManagementBloc = getIt.get();

  String errorText = "";

  @override
  void initState() {
    super.initState();
    // _pwManagementBloc.sendOtpChangeSecondPw(_user.currentUser?.userLogin ?? "");
  }

  @override
  void dispose() {
    getIt.resetLazySingleton<PasswordManagementBloc>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PasswordManagementBloc, PasswordManagementState>(
      bloc: _pwManagementBloc,
      listener: _handleListener,
      child: ScreenMain(
        appBarTitle: "change_second_password".tr(),
        resizeToAvoidBottomInset: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _UserInfoHeader(),
              AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
              ChangeSecondPasswordInputFormViewPage(),
              // SizedBox(
              //   height: MediaQuery.of(context).size.width * 1.6,
              //   child: PageView(
              //     controller: _pageController,

              //     physics: const NeverScrollableScrollPhysics(),
              //     children: [
              //       ChangePasswordVerificationPhoneNumView(),
              //       ChangeSecondPasswordInputFormViewPage(),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleListener(
    BuildContext context,
    PasswordManagementState state,
  ) async {
    if (state is PasswordManagementChangeSecondPwVerifiedOtpState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          await Future.delayed(Durations.short2);
          _pageController.nextPage(
            duration: Constant.pageViewTransitionDur,
            curve: Curves.easeInOut,
          );
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          await Future.delayed(Durations.short2);
          if (!context.mounted) return;
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    } else if (state is PasswordManagementChangeSecondPWState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showSuccessDialog(
            context,
            title: "create_second_password_success_title".tr(),
            message: "create_second_password_success_mess".tr(),
            onClosed: () {
              Navigator.popUntil(
                context,
                (route) => route.settings.name == PathRoutes.masterPage,
              );
            },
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

class _UserInfoHeader extends StatelessWidget {
  const _UserInfoHeader();

  @override
  Widget build(BuildContext context) {
    final UserManager user = getIt.get();

    return Column(
      children: [
        AppSpacing.vertical(AppDimensions.largeSpacing),
        const Hero(
          tag: Constant.profileAvatarHeroKey,
          child: CustomAvatar(size: AppDimensions.defaultAvatarRadius * 1.8),
        ),
        AppSpacing.vertical(AppDimensions.smallSpacing),
        CustomText(
          text: "${"hello".tr()}, ${user.currentUser?.userLogin}",
          textStyle: AppTextStyles.titleMedium,
          bold: true,
        ),
      ],
    );
  }
}

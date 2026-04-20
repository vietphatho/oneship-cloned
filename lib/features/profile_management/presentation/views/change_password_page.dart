import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_state.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PasswordManagementBloc pwManagementBloc = getIt.get();

    return BlocListener<PasswordManagementBloc, PasswordManagementState>(
      bloc: pwManagementBloc,
      listener: _handleListener,
      child: ScreenMain(
        appBarTitle: "change_password".tr(),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _UserInfoHeader(),
              AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
              _ChangePasswordView(),
              AppSpacing.vertical(AppDimensions.xLargeSpacing),
            ],
          ),
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, PasswordManagementState state) {
    if (state is PasswordManagementSubmitedState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showSuccessDialog(
            context,
            title: "change_pw_success_title".tr(),
            message: "change_pw_success_description".tr(),
            onClosed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
              AuthBloc authBloc = getIt.get();
              authBloc.logOut();
              FunctionUtils.handleAfterLogOut();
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

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();

  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView> {
  final PasswordManagementBloc _pwManagementBloc = getIt.get();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController currentPwController = TextEditingController();
  final TextEditingController secondPwController = TextEditingController();
  final TextEditingController newPwController = TextEditingController();
  final TextEditingController confirmPWController = TextEditingController();

  final FocusNode _currentPwNode = FocusNode();
  final FocusNode _secondPwNode = FocusNode();
  final FocusNode _newPwNode = FocusNode();
  final FocusNode _confirmNewPwNode = FocusNode();

  @override
  void dispose() {
    getIt.resetLazySingleton<PasswordManagementBloc>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.mediumSpacing,
        vertical: AppDimensions.mediumSpacing,
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.mediumSpacing,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral8),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CustomText(
            //   text: "change_password".tr(),
            //   bold: true,
            //   textStyle: AppTextStyles.titleMedium,
            // ),
            // AppSpacing.vertical(AppDimensions.largeSpacing),
            CustomTextField(
              textEditingController: currentPwController,
              lableText: "current_password".tr(),
              isRequired: true,
              obscureText: true,
              node: _currentPwNode,
              nextNode: _secondPwNode,
              textInputAction: TextInputAction.next,
              validator: Validators.validateRequiredText,
              validateMode: AutovalidateMode.onUnfocus,
              onChanged: (value) => _pwManagementBloc.currentPw = value,
            ),
            AppSpacing.vertical(AppDimensions.smallSpacing),
            CustomTextField(
              textEditingController: secondPwController,
              lableText: "second_password".tr(),
              isRequired: true,
              obscureText: true,
              node: _secondPwNode,
              nextNode: _newPwNode,
              textInputAction: TextInputAction.next,
              validator: Validators.validateRequiredText,
              validateMode: AutovalidateMode.onUnfocus,
              onChanged: (value) => _pwManagementBloc.secondPw = value,
            ),
            AppSpacing.vertical(AppDimensions.smallSpacing),
            CustomTextField(
              textEditingController: newPwController,
              lableText: "new_password".tr(),
              isRequired: true,
              obscureText: true,
              node: _newPwNode,
              nextNode: _confirmNewPwNode,
              textInputAction: TextInputAction.next,
              validator: Validators.validatePwd,
              validateMode: AutovalidateMode.onUnfocus,
              onChanged: (value) => _pwManagementBloc.newPw = value,
            ),
            AppSpacing.vertical(AppDimensions.smallSpacing),
            CustomTextField(
              textEditingController: confirmPWController,
              lableText: "confirm_new_pw".tr(),
              isRequired: true,
              obscureText: true,
              node: _confirmNewPwNode,
              validator: (value) {
                return Validators.validateConfirmPW(
                  value,
                  newPwController.text,
                );
              },
              validateMode: AutovalidateMode.onUnfocus,
            ),
            AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
            CustomButton.primaryButton(
              label: "change_password".tr(),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _pwManagementBloc.changePw();
                }
              },
            ),
          ],
        ),
      ),
    );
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

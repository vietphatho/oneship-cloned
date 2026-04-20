import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_bloc.dart';

class CreateSecondPasswordInputFormViewPage extends StatefulWidget {
  const CreateSecondPasswordInputFormViewPage({super.key});

  @override
  State<CreateSecondPasswordInputFormViewPage> createState() =>
      _CreateSecondPasswordInputFormViewPageState();
}

class _CreateSecondPasswordInputFormViewPageState
    extends State<CreateSecondPasswordInputFormViewPage> {
  final PasswordManagementBloc _pwManagementBloc = getIt.get();
  final UserManager _user = getIt.get();

  final _formKey = GlobalKey<FormState>();

  // final TextEditingController currentPwController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPWController = TextEditingController();

  // final FocusNode _currentPwNode = FocusNode();
  // final FocusNode _secondPwNode = FocusNode();
  final FocusNode _newPwNode = FocusNode();
  final FocusNode _confirmNewPwNode = FocusNode();

  String errorText = "";

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.maxFinite,
          padding: AppDimensions.mediumPaddingAll,
          margin: AppDimensions.mediumPaddingHorizontal,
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
                // CustomTextField(
                //   textEditingController: currentPwController,
                //   lableText: "current_password".tr(),
                //   isRequired: true,
                //   obscureText: true,
                //   validator: Validators.validateRequiredText,
                //   validateMode: AutovalidateMode.onUnfocus,
                // ),
                // AppSpacing.vertical(AppDimensions.mediumSpacing),
                CustomTextField(
                  textEditingController: passwordController,
                  lableText: "second_password".tr(),
                  isRequired: true,
                  obscureText: true,
                  node: _newPwNode,
                  nextNode: _confirmNewPwNode,
                  textInputAction: TextInputAction.next,
                  validator: Validators.validatePwd,
                  validateMode: AutovalidateMode.onUnfocus,
                ),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                CustomTextField(
                  textEditingController: confirmPWController,
                  lableText: "confirm_new_pw".tr(),
                  isRequired: true,
                  obscureText: true,
                  node: _confirmNewPwNode,
                  validator: (value) {
                    return Validators.validateConfirmPW(
                      value,
                      passwordController.text,
                    );
                  },
                  validateMode: AutovalidateMode.onUnfocus,
                ),
                AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
                CustomButton.primaryButton(
                  label: "create_second_pw".tr(),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _pwManagementBloc.createSecondPw(
                        phoneNum: _user.currentUser!.userPhone!,
                        secondPw: passwordController.text,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_reset_password.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_bloc.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_event.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_state.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  TextEditingController pwdController = TextEditingController();
  TextEditingController rePwdController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final isFormValid = ValueNotifier<bool>(false);
  late ForgotPasswordBloc _bloc;

  @override
  void initState() {
    super.initState();
    pwdController.addListener(_validateForm);
    rePwdController.addListener(_validateForm);
    _bloc = getIt<ForgotPasswordBloc>();
  }

  void _validateForm() {
    isFormValid.value =
        pwdController.text.isNotEmpty && rePwdController.text.isNotEmpty;
  }

  @override
  void dispose() {
    super.dispose();
    pwdController.clear();
    rePwdController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
        bloc: _bloc,
        listener: (context, state) {
          if (state is ResetPasswordState) {
            final resource = state.resource;
            if (resource.state == Result.loading) {
              CustomDialog.showLoadingDialog(context);
            } else if (resource.state == Result.success) {
              CustomDialog.hideLoadingDialog(context);
              Navigator.pushNamed(context, PathRoutes.changePwdSucceed);
            } else {
              CustomDialog.hideLoadingDialog(context);
              CustomDialog.showErrorDialog(context, message: resource.message!);
            }
          }
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              CustomTextField(
                paddingInput: AppDimensions.xSmallPaddingVertical,
                textEditingController: pwdController,
                lableText: "Mật khẩu",
                hintText: "Nhập mật khẩu",
                isRequired: true,
                obscureText: true,
                validator: Validators.validatePwd,
              ),
              CustomTextField(
                paddingInput: AppDimensions.xSmallPaddingVertical,
                textEditingController: rePwdController,
                lableText: "Xác nhận mật khẩu",
                hintText: "Nhập lại mật khẩu",
                isRequired: true,
                obscureText: true,
                validator: (value) {
                  return Validators.validateConfirmPW(
                    pwdController.text,
                    value,
                  );
                },
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder(
                valueListenable: isFormValid,
                builder: (context, bool value, _) {
                  return CustomButton(
                    isDisable: !value,
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _bloc.add(
                          ResetPasswordEvent(
                            RequestResetPassword(
                              newPassword: pwdController.text,
                              phone: _bloc.forgotPassword.phone!,
                              otp: _bloc.forgotPassword.otp!,
                            ),
                          ),
                        );
                      }
                    },
                    label: "Đặt lại mật khẩu",
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

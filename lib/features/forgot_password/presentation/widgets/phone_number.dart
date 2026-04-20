import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_bloc.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_event.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_state.dart';

class PhoneNumberComponent extends StatefulWidget {
  final Function() onPress;
  const PhoneNumberComponent({super.key, required this.onPress});

  @override
  State<PhoneNumberComponent> createState() => _PhoneNumberComponentState();
}

class _PhoneNumberComponentState extends State<PhoneNumberComponent> {
  TextEditingController phoneController = TextEditingController();
  late ForgotPasswordBloc _bloc;
  final _formKey = GlobalKey<FormState>();
  ValueNotifier<bool> isValid = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _bloc = getIt<ForgotPasswordBloc>();
    phoneController.text = _bloc.forgotPassword.phone ?? "";
    isValid.value = phoneController.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
        bloc: _bloc,
        listener: (context, state) {
          if (state is RequestOtpForgotPwdState) {
            final resource = state.resource;
            if (resource.state == Result.loading) {
              CustomDialog.showLoadingDialog(context);
            } else if (resource.state == Result.success) {
              CustomDialog.hideLoadingDialog(context);
              widget.onPress();
            } else if (resource.state == Result.error) {
              CustomDialog.hideLoadingDialog(context);
              if (resource.err != null &&
                  (resource.err as OtpError).retryAfter != 0) {
                widget.onPress();
              } else {
                CustomDialog.showErrorDialog(
                  context,
                  message: resource.message!,
                );
              }
            }
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CustomTextField(
              hintText: "Số điện thoại",
              maxLength: 10,
              keyboardType: TextInputType.number,
              validator: Validators.validateRequiredPhoneNum,
              textEditingController: phoneController,
              onChanged: (value) {
                isValid.value = phoneController.text.isNotEmpty;
              },
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomButton.primaryButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _bloc.add(RequestOtpForgotPwdEvent(phoneController.text));
                }
              },
              label: "continue".tr(),
            ),
          ],
        ),
      ),
    );
  }
}

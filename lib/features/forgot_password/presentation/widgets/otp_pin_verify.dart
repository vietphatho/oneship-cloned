import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/components/custom_button.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_text_style.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/forgot_password/data/models/request/request_verify_otp.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_bloc.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_event.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_state.dart';
import 'package:pinput/pinput.dart';

class OtpPinVerify extends StatefulWidget {
  final Function() onPress;
  const OtpPinVerify({super.key, required this.onPress});

  @override
  State<OtpPinVerify> createState() => _OtpPinVerifyState();
}

class _OtpPinVerifyState extends State<OtpPinVerify> {
  Timer? _timer;
  ValueNotifier<int> countdownTime = ValueNotifier(300);
  ValueNotifier<bool> isValid = ValueNotifier(false);
  final _formKey = GlobalKey<FormState>();
  final otpPinController = TextEditingController();
  late ForgotPasswordBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = getIt<ForgotPasswordBloc>();
    _startCountdownTime();
  }

  void _startCountdownTime() {
    if (_bloc.retryAfter != 0) {
      countdownTime.value = _bloc.retryAfter;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      countdownTime.value--;
    });
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
  }

  void _verifyOtp() {
    RequestVerifyOtp requestVerifyOtp = RequestVerifyOtp(
      phone: _bloc.forgotPassword.phone!,
      otp: otpPinController.text,
    );
    _bloc.add(VerifyOtpForgotPwdEvent(requestVerifyOtp));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
        bloc: _bloc,
        listener: (context, state) {
          if (state is VerifyOtpForgotPwdState) {
            final resource = state.resource;
            if (resource.state == Result.loading) {
              CustomDialog.showLoadingDialog(context);
            } else if (resource.state == Result.success) {
              CustomDialog.hideLoadingDialog(context);
              widget.onPress();
            } else {
              CustomDialog.showErrorDialog(context, message: resource.message!);
            }
          }
        },
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText(text: "Mã xác nhận", bold: true),
              Padding(
                padding: AppDimensions.mediumPaddingVertical,
                child: Pinput(
                  controller: otpPinController,
                  preFilledWidget: CustomText(
                    text: "0",
                    size: TextSize.h1,
                    color: AppColors.grey300,
                    bold: true,
                  ),
                  defaultPinTheme: PinTheme(
                    width: 60,
                    height: 60,
                    textStyle: TextStyle(
                      fontSize: TextSize.h1,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.grey300),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: Validators.otpPinValidator,
                  onChanged: (value) {
                    if (value.length == 4) {
                      _verifyOtp();
                    }
                    isValid.value = otpPinController.text.isNotEmpty;
                  },
                ),
              ),
              ValueListenableBuilder(
                valueListenable: countdownTime,
                builder: (context, int value, _) {
                  return CustomText(
                    text: FunctionUtils.formatRemainingTime(value),
                    color: AppColors.orange,
                    fontWeight: FontWeight.w500,
                  );
                },
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Chúng tôi đã gửi mã đến số ",
                      style: AppTextStyles.defaultTextStyle,
                    ),
                    TextSpan(
                      text: "0912 123 xxx",
                      style: TextStyle(
                        decoration: TextDecoration.none,
                        color: Colors.black,
                        fontSize: TextSize.p,
                        fontStyle: FontStyle.normal,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTextStyles.fontFamily,
                      ),
                    ),
                  ],
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Bạn chưa nhận được mã? ",
                      style: AppTextStyles.defaultTextStyle,
                    ),
                    TextSpan(
                      text: "Gửi mã",
                      style: TextStyle(
                        decoration: TextDecoration.none,
                        color: AppColors.appColor,
                        fontSize: TextSize.p,
                        fontStyle: FontStyle.normal,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTextStyles.fontFamily,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder(
                valueListenable: isValid,
                builder: (context, value, child) {
                  return CustomButton(
                    isDisable: !value,
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _verifyOtp();
                      }
                    },
                    label: "Tiếp theo",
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

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/password_management_state.dart';
import 'package:pinput/pinput.dart';

class ChangePasswordVerificationPhoneNumView extends StatefulWidget {
  const ChangePasswordVerificationPhoneNumView({super.key});

  @override
  State<ChangePasswordVerificationPhoneNumView> createState() =>
      _ChangePasswordVerificationPhoneNumViewState();
}

class _ChangePasswordVerificationPhoneNumViewState
    extends State<ChangePasswordVerificationPhoneNumView> {
  final PasswordManagementBloc _pwManagementBloc = getIt.get();
  final UserManager _user = getIt.get();

  final otpPinController = TextEditingController();
  Timer? _timer;
  ValueNotifier<int> countdownTime = ValueNotifier(300);
  final _formKey = GlobalKey<FormState>();

  String errorText = "";

  bool get _countdownExpired => _timer?.isActive == false;

  void _startCountdownTime() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      countdownTime.value--;
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
    otpPinController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener(
      bloc: _pwManagementBloc,
      listener: _handleListener,
      child: Column(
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
                  CustomText(
                    text: "otp_code".tr(),
                    bold: true,
                    textStyle: AppTextStyles.titleMedium,
                  ),
                  Padding(
                    padding: AppDimensions.mediumPaddingVertical,
                    child: _OtpInputField(
                      otpPinController: otpPinController,
                      onCompleted: (value) {
                        setState(() {});
                      },
                      onChanged: (value) {
                        setState(() {});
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
                          text: _user.currentUser?.userLogin,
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
                          text: "Gửi lại",
                          style: TextStyle(
                            decoration: TextDecoration.none,
                            color:
                                !_countdownExpired
                                    ? AppColors.neutral6
                                    : AppColors.appColor,
                            fontSize: TextSize.p,
                            fontStyle: FontStyle.normal,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppTextStyles.fontFamily,
                          ),
                          recognizer:
                              TapGestureRecognizer()..onTap = _onResendTapped,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.mediumSpacing,
                    ),
                    child: CustomButton(
                      isDisable: otpPinController.text.length < 4,
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _pwManagementBloc.verifyOtpChangeSecondPw(
                            otpPinController.text,
                          );
                        }
                      },
                      label: "continue".tr(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onResendTapped() {
    if (_countdownExpired) {
      _pwManagementBloc.sendOtpChangeSecondPw(
        _user.currentUser?.userLogin ?? "",
      );
    }
  }

  void _handleListener(BuildContext context, state) {
    if (state is PasswordManagementChangeSecondPwSendOtpState) {
      switch (state.resource.state) {
        case Result.loading:
          break;
        case Result.success:
          _startCountdownTime();
          break;
        case Result.error:
          CustomDialog.showErrorDialog(
            context,
            message:
                state.resource.message != null
                    ? "${state.resource.message?.tr()}\n${"input_pre_otp".tr()}"
                    : "",
            buttonText: "got_it".tr(),
          );
      }
    }
  }
}

class _OtpInputField extends StatelessWidget {
  const _OtpInputField({
    required this.otpPinController,
    this.onCompleted,
    this.onChanged,
  });

  final TextEditingController otpPinController;
  final void Function(String value)? onCompleted;
  final void Function(String value)? onChanged;

  @override
  Widget build(BuildContext context) {
    return Pinput(
      controller: otpPinController,
      preFilledWidget: CustomText(
        text: "_",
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
      onChanged: onChanged,
      onCompleted: onCompleted,
    );
  }
}

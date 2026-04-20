import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/overlay_loading.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:pinput/pinput.dart';

class OtpRegisterPage extends StatefulWidget {
  const OtpRegisterPage({super.key});

  @override
  State<OtpRegisterPage> createState() => _OtpRegisterPageState();
}

class _OtpRegisterPageState extends State<OtpRegisterPage> {
  final otpPinController = TextEditingController();
  late AuthBloc _authBloc;
  Timer? _timer;
  ValueNotifier<int> countdownTime = ValueNotifier(0);
  final _formKey = GlobalKey<FormState>();

  String errorText = "";

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
    _startCountdownTime();
  }

  void _startCountdownTime() {
    if (_authBloc.otpResource.data != null) {
      countdownTime.value = _authBloc.otpResource.data?.expiresIn ?? 0;
    } else {
      OtpError otpError = _authBloc.otpResource.err;
      countdownTime.value = otpError.retryAfter;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      countdownTime.value--;
    });
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
    otpPinController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      padding: AppDimensions.mediumPaddingAll,
      appBarTitle: "otp_authentication".tr(),
      child: BlocListener<AuthBloc, AuthState>(
        bloc: _authBloc,
        listener: (context, state) {
          if (state is RegisterAccountState) {
            Resource resource = state.resource;
            if (resource.state == Result.loading) {
              OverlayLoading.show(context);
            } else if (resource.state == Result.success) {
              OverlayLoading.hide(context);
              Navigator.pushNamed(context, PathRoutes.registerSuccessPage);
            } else {
              OverlayLoading.hide(context);
              CustomDialog.showErrorDialog(context, message: resource.message!);
            }
          }
        },
        child: Form(
          key: _formKey,
          child: Stack(
            children: [
              SizedBox(
                width: AppDimensions.getSize(context).width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(text: "Bước 3", bold: true, size: TextSize.h2),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    CustomText(text: "confirmation_code".tr(), bold: true),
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
                          setState(() {
                            errorText = "";
                          });
                          if (value.length == 4) {
                            _authBloc.add(
                              SetRegisterDataEvent(
                                _authBloc.requestRegisterAccount.copyWith(
                                  otp: value,
                                ),
                              ),
                            );
                            _authBloc.add(const RegisterAccountEvent());
                          }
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
                            text: "we_have_sent_the_code_to_the_number".tr(),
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
                            text: "have_not_received_code_yet".tr(),
                            style: AppTextStyles.defaultTextStyle,
                          ),
                          TextSpan(
                            text: "resend".tr(),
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
                  ],
                ),
              ),
              Positioned(
                bottom: 16,
                width:
                    AppDimensions.getSize(context).width -
                    AppDimensions.xxxLargeSpacing,
                child: CustomButton(
                  isDisable: otpPinController.text.isEmpty,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _authBloc.add(
                        SetRegisterDataEvent(
                          _authBloc.requestRegisterAccount.copyWith(
                            otp: otpPinController.text,
                          ),
                        ),
                      );
                      _authBloc.add(const RegisterAccountEvent());
                    }
                  },
                  label: "continue".tr(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/components/custom_button.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_bloc.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/bloc/forgot_password_state.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/widgets/change_password.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/widgets/otp_pin_verify.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/widgets/phone_number.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_state.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  int currentIndex = 0;
  PageController controller = PageController();
  late ForgotPasswordBloc _forgotPasswordBloc;

  @override
  void initState() {
    super.initState();
    _forgotPasswordBloc = getIt<ForgotPasswordBloc>();
  }

  void _nextStep() {
    _forgotPasswordBloc.updatePage(_forgotPasswordBloc.currentPage + 1);
    controller.jumpToPage(_forgotPasswordBloc.currentPage + 1);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
          bloc: _forgotPasswordBloc,
          builder: (context, state) {
            return Stack(
              children: [
                Container(
                  width: AppDimensions.getSize(context).width,
                  color: AppColors.orange,
                  padding: const EdgeInsets.all(AppDimensions.mediumSpacing),
                  child: Column(
                    children: [
                      Container(
                        alignment: Alignment.centerLeft,
                        child: CustomButton(
                          onPressed: () {
                            if (_forgotPasswordBloc.currentPage == 0) {
                              Navigator.pop(context);
                            } else {
                              _forgotPasswordBloc.updatePage(
                                _forgotPasswordBloc.currentPage - 1,
                              );
                              controller.jumpToPage(
                                _forgotPasswordBloc.currentPage - 1,
                              );
                            }
                          },
                          child: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const _Logo(),
                      const SizedBox(height: 20),
                      CustomText(
                        text: "Quên mật khẩu",
                        color: Colors.white,
                        size: TextSize.h3,
                        bold: true,
                      ),
                      const SizedBox(height: 5),
                      const CustomText(
                        text:
                            "Đừng lo. Hãy nhập số điện thoại hoặc email đăng ký tài khoản",
                        textAlign: TextAlign.center,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  top: 220,
                  child: Container(
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.mediumSpacing,
                      vertical: AppDimensions.xxxLargeSpacing,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: PageView(
                      controller: controller,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        PhoneNumberComponent(onPress: _nextStep),
                        OtpPinVerify(onPress: _nextStep),
                        ChangePassword(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashBloc _splashBloc = getIt.get();

    return BlocBuilder<SplashBloc, SplashState>(
      bloc: _splashBloc,
      builder: (context, state) {
        return state.logoFilePath.isEmpty
            ? Image.asset(
              ImagePath.logo,
              width: 250,
              fit: BoxFit.contain,
              color: Colors.white,
            )
            : Image.file(
              File(state.logoFilePath),
              width: 250,
              fit: BoxFit.contain,
              color: Colors.white,
            );
      },
    );
  }
}

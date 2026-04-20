import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/app_version_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/shimmer_image.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_state.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_state.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();

  static const Key phoneNumTextFieldKey = Key("phone_num_key");
  static const Key passwordTextFieldKey = Key("password_key");
  static const Key loginButtonKey = Key("login_button_key");
}

class _LoginPageState extends State<LoginPage> {
  late AuthBloc _authBloc;
  final UserBloc _userBloc = getIt.get();

  TextEditingController phoneController = TextEditingController();
  TextEditingController pwdController = TextEditingController();

  final FocusNode _phoneNumNode = FocusNode();
  final FocusNode _pwNode = FocusNode();

  final _formKey = GlobalKey<FormState>();

  final isFormValid = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
    phoneController.addListener(_validateForm);
    pwdController.addListener(_validateForm);
  }

  void _validateForm() {
    isFormValid.value =
        phoneController.text.isNotEmpty && pwdController.text.isNotEmpty;
  }

  @override
  void dispose() {
    phoneController.clear();
    pwdController.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          height: AppDimensions.getSize(context).height,
          child: BlocListener<AuthBloc, AuthState>(
            bloc: _authBloc,
            listener: _handleListener,
            child: BlocListener<UserBloc, UserState>(
              bloc: _userBloc,
              listener: _handleUserBlocListener,
              child: Stack(
                children: [
                  Container(
                    height: AppDimensions.getSize(context).height / 3.5,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.appColor,
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                      ),
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(top: kToolbarHeight),
                    child: const _FloatingLogo(),
                  ),
                  const Positioned(
                    top: -30,
                    left: -20,
                    child: _FloatingSphere(),
                  ),
                  Positioned(
                    top: AppDimensions.getSize(context).height / 5,
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Form(
                      key: _formKey,
                      child: Container(
                        padding: AppDimensions.mediumPaddingHorizontal,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // CustomText(
                            //   text: "welcome_to_oneship".tr(),
                            //   size: TextSize.h2,
                            //   bold: true,
                            // ),
                            const Center(child: _Logo()),
                            AppSpacing.vertical(AppDimensions.mediumSpacing),
                            Align(
                              alignment: Alignment.center,
                              child: CustomText(
                                text:
                                    "order_connection_optimal_input_for_senders"
                                        .tr(),
                                textStyle: AppTextStyles.bodyMedium,
                                color: AppColors.neutral5,
                              ),
                            ),
                            const SizedBox(height: 50),
                            CustomTextField(
                              textEditingController: phoneController,
                              lableText: "phone_number".tr(),
                              hintText: "enter_phone_number".tr(),
                              maxLength: 10,
                              isRequired: true,
                              validator: Validators.validateRequiredPhoneNum,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              node: _phoneNumNode,
                              nextNode: _pwNode,
                            ),
                            AppSpacing.vertical(AppDimensions.mediumSpacing),
                            // GestureDetector(
                            //   onTap: () {
                            //     Navigator.pushNamed(
                            //       context,
                            //       PathRoutes.forgotPasswordPage,
                            //     );
                            //   },
                            //   child: Align(
                            //     alignment: Alignment.centerRight,
                            //     child: CustomText(
                            //       text: "forgot_password".tr(),
                            //       color: AppColors.appColor,
                            //       bold: true,
                            //     ),
                            //   ),
                            // ),
                            CustomTextField(
                              textEditingController: pwdController,
                              lableText: "password".tr(),
                              hintText: "enter_password".tr(),
                              isRequired: true,
                              obscureText: true,
                              validator: Validators.validatePwd,
                              node: _pwNode,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (value) {
                                _onLoginPressed();
                              },
                            ),
                            const SizedBox(height: 50),
                            ValueListenableBuilder(
                              valueListenable: isFormValid,
                              builder: (context, bool value, _) {
                                return CustomButton.primaryButton(
                                  onPressed: !value ? null : _onLoginPressed,
                                  label: "login".tr(),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomText(
                                  text: "dont_have_an_account".tr(),
                                  color: AppColors.grey600,
                                ),
                                CustomButton(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      PathRoutes.checkCommitmentPage,
                                    );
                                  },
                                  child: CustomText(
                                    text: "register".tr(),
                                    color: AppColors.appColor,
                                    bold: true,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            const AppVersionWidget(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, AuthState state) {
    if (state is AuthLoginState) {
      final result = state.resourceLogin;
      if (result.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (result.state == Result.success) {
        CustomDialog.hideLoadingDialog(context);

        final userBloc = getIt<UserBloc>();
        userBloc.fetchUserInfo();
      } else if (result.state == Result.error) {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(context, message: result.message!);
      }
    }
  }

  void _onLoginPressed() {
    if (_formKey.currentState!.validate()) {
      _authBloc.add(LoginEvent(phoneController.text, pwdController.text));
    }
  }

  void _handleUserBlocListener(BuildContext context, UserState state) {
    if (state is GetUserInfoState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          final userManager = getIt<UserManager>();
          final userDocumentBloc = getIt.get<UserDocumentBloc>();
          UserModel user = state.resource.data!;

          SecureStorage.setSecureData(KeyStorage.userId, user.id!);
          userManager.setUser(user);
          userDocumentBloc.checkDocument(user.id!);

          Navigator.pushReplacementNamed(context, PathRoutes.masterPage);
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          break;
      }
    }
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
        return ShimmerImage(
          width: MediaQuery.of(context).size.width * 0.7,
          image:
              state.logoFilePath.isEmpty
                  ? const AssetImage(ImagePath.logo)
                  : FileImage(File(state.logoFilePath)),
        );
      },
    );
  }
}

class _FloatingLogo extends StatefulWidget {
  final double amplitude;
  final Duration duration;

  const _FloatingLogo({
    super.key,
    this.amplitude = 8,
    this.duration = const Duration(milliseconds: 2800),
  });

  @override
  State<_FloatingLogo> createState() => _FloatingLogoState();
}

class _FloatingLogoState extends State<_FloatingLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);

    _animation = Tween<double>(
      begin: -widget.amplitude,
      end: widget.amplitude,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: child,
        );
      },
      child: Opacity(
        opacity: 0.5,
        child: Image.asset(
          ImagePath.logoBreak,
          fit: BoxFit.contain,
        ), // Logo placeholder
      ),
    );
  }
}

class _FloatingSphere extends StatefulWidget {
  final double amplitude;
  final Duration duration;

  const _FloatingSphere({
    super.key,
    this.amplitude = 6,
    this.duration = const Duration(milliseconds: 3200),
  });

  @override
  State<_FloatingSphere> createState() => _FloatingSphereState();
}

class _FloatingSphereState extends State<_FloatingSphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);

    _animation = Tween<double>(
      begin: -widget.amplitude,
      end: widget.amplitude,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: child,
        );
      },
      child: Container(
        height: 148,
        width: 148,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white.withAlpha(10), Colors.white.withAlpha(50)],
          ),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

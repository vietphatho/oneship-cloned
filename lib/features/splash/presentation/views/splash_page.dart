import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_event.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_state.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_state.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final SplashBloc _splashBloc = getIt<SplashBloc>();
  final UserBloc _userBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    try {
      final LatLng? _ = await LocationManager.getLocation();
    } catch (_) {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _splashBloc.add(
          SplashLocationPermissionDeniedEvent(
            permanentlyDenied: permission == LocationPermission.deniedForever,
          ),
        );
      }
      // Allow app startup to continue when location is unavailable or denied.
    } finally {
      _splashBloc.add(const CheckOnboardingEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SplashBloc, SplashState>(
      bloc: _splashBloc,
      listener: _handleListener,
      builder: (context, state) {
        return BlocListener<UserBloc, UserState>(
          bloc: _userBloc,
          listener: _handleUserBlocListener,
          child: Scaffold(
            body: Container(
              color: AppColors.appColor,
              child: Center(
                child:
                    state.logoFilePath.isEmpty
                        ? Image.asset(
                          ImagePath.logo,
                          width: 250,
                          height: 250,
                          fit: BoxFit.contain,
                          color: Colors.white,
                        )
                        : Image.file(
                          File(state.logoFilePath),
                          width: 250,
                          height: 250,
                          fit: BoxFit.contain,
                          color: Colors.white,
                        ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleListener(BuildContext context, SplashState state) {
    if (state is SplashLocationPermissionDeniedState) {
      _handleLocationPermissionDeniedState(context, state);
    } else if (state is OnboardingState) {
      Navigator.pushReplacementNamed(context, PathRoutes.onboardingPage);
    } else if (state is GetCurrentUserState) {
      if (state.resource) {
        final userBloc = getIt.get<UserBloc>();
        userBloc.fetchUserInfo();
      } else {
        Navigator.pushReplacementNamed(context, PathRoutes.loginPage);
      }
    }
  }

  void _handleLocationPermissionDeniedState(
    BuildContext context,
    SplashLocationPermissionDeniedState state,
  ) {
    if (!state.permanentlyDenied) return;

    CustomDialog.showQuestionDialog(
      context,
      title: "notification",
      message:
          "OneShip cần quyền vị trí để nhận đơn, điều hướng và cập nhật hành trình giao hàng.",
      positiveButtonText: "settings",
      negativeButtonText: "skip",
      onPositiveTapped: Geolocator.openAppSettings,
    );
  }

  void _handleUserBlocListener(BuildContext context, UserState state) {
    if (state is GetUserInfoState) {
      switch (state.resource.state) {
        case Result.success:
          final userManager = getIt<UserManager>();
          final userDocumentBloc = getIt.get<UserDocumentBloc>();
          UserModel user = state.resource.data!;

          SecureStorage.setSecureData(KeyStorage.userId, user.id!);
          userManager.setUser(user);
          userDocumentBloc.checkDocument(user.id!);

          Navigator.pushReplacementNamed(context, PathRoutes.masterPage);
          break;
        case Result.error:
          final authBloc = getIt.get<AuthBloc>();
          authBloc.logOut();
          Navigator.pushReplacementNamed(context, PathRoutes.loginPage);
          break;
        default:
      }
    }
  }
}

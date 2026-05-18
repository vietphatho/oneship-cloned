import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/splash/data/models/get_system_config_response.dart';

abstract class SplashState {
  final Resource<GetSystemConfigResponse> systemConfig;
  final String logoFilePath;

  const SplashState({required this.systemConfig, required this.logoFilePath});
}

class SplashInitState extends SplashState {
  const SplashInitState({
    required super.systemConfig,
    required super.logoFilePath,
  });
}

class OnboardingState extends SplashState {
  const OnboardingState({
    required super.systemConfig,
    required super.logoFilePath,
  });
}

class GetCurrentUserState extends SplashState {
  final bool resource;
  const GetCurrentUserState(
    this.resource, {
    required super.systemConfig,
    required super.logoFilePath,
  });
}

class SplashThemeConfigChangedState extends SplashState {
  final ThemeMode themeMode;

  const SplashThemeConfigChangedState(
    this.themeMode, {
    required super.systemConfig,
    required super.logoFilePath,
  });
}

class SplashLocationPermissionDeniedState extends SplashState {
  final bool permanentlyDenied;

  const SplashLocationPermissionDeniedState({
    required this.permanentlyDenied,
    required super.systemConfig,
    required super.logoFilePath,
  });
}

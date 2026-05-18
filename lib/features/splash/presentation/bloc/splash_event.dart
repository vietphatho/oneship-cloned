import 'package:flutter/material.dart';

abstract class SplashEvent {
  const SplashEvent();
}

class CheckOnboardingEvent extends SplashEvent {
  const CheckOnboardingEvent();
}

class SetOnboardingEvent extends SplashEvent {
  const SetOnboardingEvent();
}

class GetCurrentUserEvent extends SplashEvent {}

class SplashLoadThemeConfigEvent extends SplashEvent {
  const SplashLoadThemeConfigEvent();
}

class SplashChangeThemeConfigEvent extends SplashEvent {
  final ThemeMode themeMode;

  const SplashChangeThemeConfigEvent(this.themeMode);
}

class SplashGetSystemConfigEvent extends SplashEvent {
  const SplashGetSystemConfigEvent();
}

class SplashLoadLocalLogoEvent extends SplashEvent {
  const SplashLoadLocalLogoEvent();
}

class SplashLocationPermissionDeniedEvent extends SplashEvent {
  final bool permanentlyDenied;

  const SplashLocationPermissionDeniedEvent({required this.permanentlyDenied});
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/features/splash/data/repositories/system_repository.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_event.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_state.dart';

@lazySingleton
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  bool _isFirstApp = true;
  bool get isFirstApp => _isFirstApp;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  final SystemRepository _repository;

  SplashBloc(this._repository)
    : super(
        SplashInitState(systemConfig: Resource.loading(), logoFilePath: ""),
      ) {
    on<CheckOnboardingEvent>(_onBoardingEvent);
    on<SetOnboardingEvent>(_setOnboardingEvent);
    on<GetCurrentUserEvent>(_getUserInfoEvent);
    on<SplashLoadThemeConfigEvent>(_loadThemeConfigEvent);
    on<SplashChangeThemeConfigEvent>(_changeThemeConfigEvent);
    on<SplashGetSystemConfigEvent>(_onGetSystemConfig);
    on<SplashLoadLocalLogoEvent>(_onLoadLogo);
    on<SplashLocationPermissionDeniedEvent>(_onLocationPermissionDenied);
  }

  //check variable storage onBoarding to navigate Onboarding page
  void _onBoardingEvent(CheckOnboardingEvent event, Emitter emit) async {
    final result = await SecureStorage.getSecureData(KeyStorage.onBoardingApp);
    _isFirstApp = result == null || result.isEmpty;

    if (_isFirstApp) {
      emit(
        OnboardingState(
          systemConfig: state.systemConfig,
          logoFilePath: state.logoFilePath,
        ),
      );
    } else {
      add(GetCurrentUserEvent());
    }
  }

  //set onBoarding storge is true
  void _setOnboardingEvent(SetOnboardingEvent event, Emitter emit) async {
    await SecureStorage.setSecureData(KeyStorage.onBoardingApp, "onBoarding");
    // getIt.resetLazySingleton<SplashBloc>();
  }

  void _getUserInfoEvent(GetCurrentUserEvent event, Emitter emit) async {
    String id = await SecureStorage.getSecureData(KeyStorage.userId) ?? "";
    if (id.isNotEmpty) {
      emit(
        GetCurrentUserState(
          true,
          systemConfig: state.systemConfig,
          logoFilePath: state.logoFilePath,
        ),
      );
    } else {
      emit(
        GetCurrentUserState(
          false,
          systemConfig: state.systemConfig,
          logoFilePath: state.logoFilePath,
        ),
      );
    }
  }

  FutureOr<void> _loadThemeConfigEvent(
    SplashLoadThemeConfigEvent event,
    Emitter<SplashState> emit,
  ) async {
    String? themeModeConfig = await SecureStorage.getSecureData(
      KeyStorage.themeModeKey,
    );

    if (themeModeConfig == ThemeMode.light.name) {
      _themeMode = ThemeMode.light;
      emit(
        SplashThemeConfigChangedState(
          ThemeMode.light,
          systemConfig: state.systemConfig,
          logoFilePath: state.logoFilePath,
        ),
      );
    } else if (themeModeConfig == ThemeMode.dark.name) {
      _themeMode = ThemeMode.dark;
      emit(
        SplashThemeConfigChangedState(
          ThemeMode.dark,
          systemConfig: state.systemConfig,
          logoFilePath: state.logoFilePath,
        ),
      );
    } else {
      _themeMode = ThemeMode.system;
      emit(
        SplashThemeConfigChangedState(
          ThemeMode.system,
          systemConfig: state.systemConfig,
          logoFilePath: state.logoFilePath,
        ),
      );
    }
  }

  FutureOr<void> _changeThemeConfigEvent(
    SplashChangeThemeConfigEvent event,
    Emitter<SplashState> emit,
  ) {
    SecureStorage.setSecureData(KeyStorage.themeModeKey, event.themeMode.name);
    _themeMode = event.themeMode;
    emit(
      SplashThemeConfigChangedState(
        event.themeMode,
        systemConfig: state.systemConfig,
        logoFilePath: state.logoFilePath,
      ),
    );
  }

  FutureOr<void> _onLoadLogo(
    SplashLoadLocalLogoEvent event,
    Emitter<SplashState> emit,
  ) async {
    final logo = await _repository.loadLocalLogo();
    emit(
      SplashInitState(
        systemConfig: state.systemConfig,
        logoFilePath: logo ?? "",
      ),
    );
  }

  FutureOr<void> _onGetSystemConfig(
    SplashGetSystemConfigEvent event,
    Emitter<SplashState> emit,
  ) async {
    emit(
      SplashInitState(
        systemConfig: Resource.loading(),
        logoFilePath: state.logoFilePath,
      ),
    );
    final response = await _repository.getSystemConfig();
    emit(
      SplashInitState(systemConfig: response, logoFilePath: state.logoFilePath),
    );

    var companyLogo = response.data?.companyLogo;
    if (response.state == Result.success &&
        (companyLogo?.isNotEmpty ?? false)) {
      final logoFilePath = await _repository.downloadAndSaveLogo(companyLogo!);
      emit(
        SplashInitState(
          systemConfig: state.systemConfig,
          logoFilePath: logoFilePath,
        ),
      );
    }
  }

  void _onLocationPermissionDenied(
    SplashLocationPermissionDeniedEvent event,
    Emitter<SplashState> emit,
  ) {
    emit(
      SplashLocationPermissionDeniedState(
        permanentlyDenied: event.permanentlyDenied,
        systemConfig: state.systemConfig,
        logoFilePath: state.logoFilePath,
      ),
    );
  }

  @PostConstruct()
  void init() {
    add(const SplashLoadThemeConfigEvent());
    add(const SplashLoadLocalLogoEvent());
    add(const SplashGetSystemConfigEvent());
  }

  void changeThemeMode(ThemeMode themeMode) {
    add(SplashChangeThemeConfigEvent(themeMode));
  }
}

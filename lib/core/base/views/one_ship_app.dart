import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/network/network_utils.dart';
import 'package:oneship_mobile/core/routes/app_navigator.dart';
import 'package:oneship_mobile/core/routes/app_routes.dart';
import 'package:oneship_mobile/core/routes/route_observer_page.dart';
import 'package:oneship_mobile/core/services/app_lifecycle_observer.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/themes/app_scroll_behavior.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_state.dart';

class OneShipApp extends StatelessWidget {
  const OneShipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: const [Locale('vi')],
      path: 'assets/langs',
      fallbackLocale: const Locale('vi'),
      child: const _OneShipMaterialApp(),
    );
  }
}

class _OneShipMaterialApp extends StatefulWidget {
  const _OneShipMaterialApp();

  @override
  State<_OneShipMaterialApp> createState() => _OneShipMaterialAppState();
}

class _OneShipMaterialAppState extends State<_OneShipMaterialApp> {
  final _routeObserver = RouteObserverPage();
  late final AppLifecycleObserver _observer;
  final HomeBloc _homeBloc = getIt.get();
  final SplashBloc _splashBloc = getIt.get();
  final MapBloc _mapBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    NetworkUtils.listen();
    _observer = AppLifecycleObserver(_onAppStateChanged);
    _observer.start();
  }

  @override
  void dispose() {
    _observer.dispose();
    super.dispose();
  }

  void _onAppStateChanged(AppLifecycleState state) {
    if (!_homeBloc.isSocketConnected) return;

    switch (state) {
      case AppLifecycleState.paused:
        LocationManager.switchToBackgroundSettings();
        _mapBloc
          ..stopSmoothLocation()
          ..stopSmoothHeading();
        break;
      case AppLifecycleState.resumed:
        LocationManager.switchToForegroundSettings();
        break;
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: BlocBuilder<SplashBloc, SplashState>(
          bloc: _splashBloc,
          buildWhen: (_, state) => state is SplashThemeConfigChangedState,
          builder: (context, state) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              onGenerateRoute: AppRoutes.generateRoutes,
              navigatorKey: AppNavigator.globalKey,
              navigatorObservers: [_routeObserver],
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: _splashBloc.themeMode,
              scrollBehavior: AppScrollBehavior(),
            );
          },
        ),
      ),
    );
  }
}

// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_bottom_navigation.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/configuration_management.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/routes/route_observer_page.dart';
import 'package:oneship_mobile/core/services/push_notification.dart';
import 'package:oneship_mobile/core/services/socket_service.dart';
import 'package:oneship_mobile/core/services/sound_effect.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/delivery/data/const/package_enum.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_state.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_state.dart';
import 'package:oneship_mobile/features/home/presentation/views/incoming_packages_receving_dialog.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/home_drawer.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';

class MasterPage extends StatefulWidget {
  const MasterPage({super.key});

  @override
  State<MasterPage> createState() => _MasterPageState();
}

class _MasterPageState extends State<MasterPage> {
  final HomeBloc _homeBloc = getIt<HomeBloc>();
  final AuthBloc _authBloc = getIt.get();
  final PackageAssignmentBloc _pkgAssignmentBloc = getIt.get();
  final DeliveryBloc _deliveryBloc = getIt.get();
  // final TspMapController _tspMapController = getIt.get();
  final MapBloc _mapBloc = getIt.get();
  final SoundEffect _soundEffect = getIt.get();

  int currentPageIndex = 0;

  List<BottomNavItem> items = List.from(BottomNavItem.values);
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    PushNotification.registerFCMListener(
      onMessageOpenedApp: _onMessageOpenedApp,
      onHasInitialMessage: _onHasInitialMessage,
      onTokenRefreshed: _authBloc.updateFcmToken,
    );
    _updateFcmToken();

    if (!ConfigurationManagement.incomeVisibility) {
      items.remove(BottomNavItem.income);
    }
    _pages = items.map((e) => e.page).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HomeDrawer(),
      backgroundColor: AppTheme.getColorScheme(context).background,
      body: BlocConsumer<HomeBloc, HomeState>(
        bloc: _homeBloc,
        listenWhen: (_, state) => state is HomeExportedLogsState,
        listener: _handleListener,
        builder: (context, state) {
          int currentIndex = _homeBloc.indexBottom;
          return BlocListener<PackageAssignmentBloc, PackageAssignmentState>(
            bloc: _pkgAssignmentBloc,
            listener: _handlePkgAssigmentStateListener,
            child: Column(
              children: [
                Expanded(
                  child: IndexedStack(index: currentIndex, children: _pages),
                ),
                CustomBottomNavigation(
                  items: items,
                  onTap: _homeBloc.redirectBottomNavigationView,
                  currentIndex: currentIndex,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _onHasInitialMessage(RemoteMessage message) async {
    await Future.delayed(const Duration(seconds: 1));
    final jsonData = message.data;
    final jsonDecoded = jsonDecode(jsonData["notification"]);
    final AssignedPackage packageInfo = AssignedPackage.fromJson(jsonDecoded);
    if (packageInfo.type == SocketEvent.pkgAssigned) {
      if (!_homeBloc.isSocketConnected) {
        _homeBloc.changeOnlineStatus(true);
        Future.delayed(const Duration(seconds: 2)).then((_) {
          int remainingTimeOut = packageInfo.getRemainingTimeOut();
          if (remainingTimeOut <= 0) return;
          _pkgAssignmentBloc.showIncomingAssignedPackage(packageInfo);
        });
      }
    }
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    final jsonData = message.data;
    final jsonDecoded = jsonDecode(jsonData["notification"]);
    final AssignedPackage packageInfo = AssignedPackage.fromJson(jsonDecoded);
    if (packageInfo.type == SocketEvent.pkgAssigned) {
      int remainingTimeOut = packageInfo.getRemainingTimeOut();
      if (remainingTimeOut <= 0) return;
      _pkgAssignmentBloc.showIncomingAssignedPackage(packageInfo);
    }
  }

  void _updateFcmToken() async {
    final fcmToken = await SecureStorage.getSecureData(KeyStorage.fcmTokenKey);
    _authBloc.updateFcmToken(fcmToken ?? "");
  }

  void _handleListener(BuildContext context, HomeState state) {
    if (state is HomeExportedLogsState) {
      switch (state.data.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.data.message ?? "",
          );
          break;
      }
    }
  }

  void _handlePkgAssigmentStateListener(
    BuildContext context,
    PackageAssignmentState state,
  ) async {
    if (!context.mounted) return;

    if (state is PackageAsmtIncomingAssignedState) {
      PushNotification.show(
        title: "has_order_noti_title".tr(),
        message: "has_order_noti_mess".tr(
          args: [state.pkg.shop?.shopName ?? ""],
        ),
        autoClose: true,
      );
      IncomingPackagesRecevingDialog.show(context);
    } else if (state is PackageAsmtAcceptedState) {
      final resource = state.pkg;
      if (resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (resource.state == Result.success) {
        CustomDialog.hideLoadingDialog(context);
        _deliveryBloc.currentPackage = _pkgAssignmentBloc.currentPackage;
        await Future.delayed(const Duration(minutes: 1));
        _deliveryBloc.refreshExistedPkgData(
          isWaitingApproval: _pkgAssignmentBloc.isProgressAssigned,
        );
      } else if (resource.state == Result.error) {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(context, message: resource.message!);
      }
    } else if (state is PackageAsmtRejectedState) {
    } else if (state is PackageAsmtSelectedState) {
      _handleAfterShipperSelected(state.packageId);
    } else if (state is PackageAsmtHasRequiredTaskState) {
      _handleHasRequiredTask(state.packageId);
    } else if (state is PackageAsmtNotSelectedState) {
      _handleAfterShipperUnselected();
    } else if (state is PackageAsmtGetIncompletedPkgState) {
      var pkgStatus = state.packageExists.data?.data.firstOrNull?.status;

      if (pkgStatus == PackageStatus.handOverPending.value) {
        CustomDialog.showAlertDialog(
          context,
          message: "your_pkg_is_sos_pending".tr(),
          onClosed: () {
            _homeBloc.changeOnlineStatus(false);
          },
        );
      } else {
        CustomDialog.showQuestionDialog(
          context,
          message: "order_not_yet_completed".tr(),
          onPositiveTapped:
              () => _deliveryBloc.handlePackageExist(state.packageExists.data!),
          onNegativeTapped: () => _homeBloc.changeOnlineStatus(false),
        );
      }
    } else if (state is PackageAsmtGetTransferedShipperInfoState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          _soundEffect.playCompleted();
          CustomDialog.showAlertDialog(
            context,
            message: "take_over_pending_mess".tr(),
            title: "SoS",
            closeText: "yes",
            onClosed: () {
              _deliveryBloc.navigateToTransferedShipper(state.resource.data!);
            },
          );
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          break;
      }
    } else if (state is PackageAsmtRefreshedPkgDataState) {
      _handleRefreshPkgData();
    }
  }

  void _handleAfterShipperSelected(String packageId) {
    // _homeBloc.setTrackingMode(TrackingMode.navigation);
    _mapBloc.setTrackingMode(TrackingMode.navigation);
    _deliveryBloc.currentPackage = _pkgAssignmentBloc.currentPackage;

    final name = RouteObserverPage.currentRoute;
    if (name == PathRoutes.masterPage) {
      final SoundEffect soundEffect = getIt.get();
      soundEffect.playCompleted();

      CustomDialog.hideLoadingDialog(context);
      CustomDialog.showSuccessDialog(
        context,
        message: "you_received_package",
        closeText:
            _deliveryBloc.packageId != null ? "confirm" : "navigate_to_shop",
        onClosed: () => _deliveryBloc.handlePackageSelected(packageId),
      );
    } else {
      _deliveryBloc.handlePackageSelected(packageId);
      PushNotification.show(
        title: "package_accepted".tr(),
        message: "package_accepted_des".tr(),
        type: PushNotificationType.accepted,
      );
    }
  }

  void _handleHasRequiredTask(String packageId) {
    // _homeBloc.setTrackingMode(TrackingMode.navigation);
    _mapBloc.setTrackingMode(TrackingMode.navigation);
    _deliveryBloc.currentPackage = _pkgAssignmentBloc.currentPackage;

    final name = RouteObserverPage.currentRoute;
    if (name == PathRoutes.masterPage) {
      final SoundEffect soundEffect = getIt.get();
      soundEffect.playCompleted();

      CustomDialog.hideLoadingDialog(context);
      CustomDialog.showAlertDialog(
        context,
        title: "has_required_task".tr(),
        message: "has_required_task_desc".tr(),
        closeText:
            _deliveryBloc.packageId != null ? "confirm" : "navigate_to_shop",
        onClosed: () => _deliveryBloc.handlePackageSelected(packageId),
      );
    } else {
      _deliveryBloc.handlePackageSelected(packageId);
      PushNotification.show(
        title: "has_required_task".tr(),
        message: "has_required_task_desc".tr(),
        type: PushNotificationType.accepted,
      );
    }
  }

  void _handleAfterShipperUnselected() {
    final name = RouteObserverPage.currentRoute;
    if (name == PathRoutes.masterPage) {
      CustomDialog.showErrorDialog(
        context,
        message: "you_has_been_rejected_for_this_package",
        title: "notice",
      );
    } else {
      PushNotification.show(
        title: "package_rejected".tr(),
        message: "package_rejected_des".tr(),
        type: PushNotificationType.rejected,
      );
    }
  }

  void _handleRefreshPkgData() {
    CustomDialog.showAlertDialog(
      context,
      message: "pkg_has_been_updated".tr(),
      closeText: "yes".tr(),
      onClosed: () async {
        Navigator.popUntil(context, ModalRoute.withName(PathRoutes.masterPage));

        await Future.delayed(Durations.long2);
        _homeBloc.changeOnlineStatus(false);

        await Future.delayed(Durations.extralong4);
        _homeBloc.changeOnlineStatus(true);
      },
    );
  }
}

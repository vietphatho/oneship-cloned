import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/confetti_overlay_effect.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/liquid_glass_view.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/error_code.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/routes/route_observer_page.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/logger.dart';
import 'package:oneship_mobile/core/utils/snap_to_route_optimization.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/const/package_enum.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/package.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/route_path.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_event.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_bloc.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/views/combine_order_dialog.dart';
import 'package:oneship_mobile/features/home/presentation/views/non_sequential_delivery_dialog.dart';
import 'package:oneship_mobile/features/home/presentation/views/return_orders_confirmation_dialog.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/app_bar_home.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/bottom_home_status.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/map_view.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/my_location_pointer.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/processing_asignment_bar.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/shipment_info.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class ShipperWorkingView extends StatefulWidget {
  const ShipperWorkingView({super.key});

  @override
  State<ShipperWorkingView> createState() => _ShipperWorkingViewState();
}

class _ShipperWorkingViewState extends State<ShipperWorkingView>
    with WidgetsBindingObserver {
  final TspMapController _tspMapController = getIt.get();
  final MapBloc _mapBloc = getIt.get();
  final PackageAssignmentBloc _pkgAssignmentBloc = getIt.get();
  final DeliveryBloc _deliveryBloc = getIt.get();
  final HomeBloc _homeBloc = getIt.get();
  final PaymentBloc _paymentBloc = getIt.get();
  final OrderManagementBloc _orderManagementBloc = getIt.get();

  VietmapController? get _mapCtrl => _tspMapController.mapController;

  List<Symbol> _ordersSymbol = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    LocationManager.removeListener();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        logger.f('App resumed');
        if (!_pkgAssignmentBloc.socketService.isConnected &&
            _homeBloc.isSocketConnected) {
          _pkgAssignmentBloc.connectSocket();
        }
        break;
      case AppLifecycleState.inactive:
        logger.i('App inactive');
        break;
      case AppLifecycleState.paused:
        logger.e('App paused');
        // _deliveryBloc.disconnectSocket();
        break;
      case AppLifecycleState.detached:
        logger.e('App detached');
        break;
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.loose,
      children: [
        BlocConsumer<DeliveryBloc, DeliveryState>(
          bloc: _deliveryBloc,
          listener: _handleDeliveryStateListener,
          builder: (context, state) {
            return Stack(
              children: [
                const RepaintBoundary(child: MapView()),
                // if (_mapCtrl != null) const MyLocationPointer(),
                BlocBuilder<MapBloc, MapState>(
                  bloc: _mapBloc,
                  buildWhen: (pre, cur) => pre.mapCtrl != cur.mapCtrl,
                  builder: (context, state) {
                    if (state.mapCtrl == null) {
                      return const SizedBox();
                    }
                    return const MyLocationPointer();
                  },
                ),
                if (!_homeBloc.isSocketConnected)
                  LiquidGlassView(
                    opacity: 0,
                    child: Container(color: Colors.black.valueOpacity(0.3)),
                  ),
                Positioned(
                  bottom: AppDimensions.xSmallSpacing,
                  width: AppDimensions.getScreenWidth(context),
                  child: Column(
                    children: [
                      const BottomHomeStatus(),
                      if (_deliveryBloc.canShowNavigationInfo)
                        const ShipmentInfo(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              const AppBarHome(),
              BlocBuilder(
                bloc: _pkgAssignmentBloc,
                builder: (context, _) {
                  return ProcessingAssignmentBar(
                    visible: _pkgAssignmentBloc.isProgressAssigned,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleDeliveryStateListener(
    BuildContext context,
    DeliveryState state,
  ) async {
    if (!context.mounted) return;

    if (state is PickupPackageState) {
      final resource = state.resource;
      if (resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (resource.state == Result.success) {
        _handleStartPickUpOrders();
      } else if (resource.state == Result.error) {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(context, message: resource.message);
      }
    } else if (state is PickupIncompletedPackageState) {
      final resource = state.resource;
      if (resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (resource.state == Result.success) {
        _handleStartPickUpOrders();
      } else if (resource.state == Result.error) {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(context, message: resource.message);
      }
    } else if (state is ConfirmArrivedState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          if (state.resource.errorCode == ErrorCodeEnum.package079.key) {
            Navigator.pushNamed(context, PathRoutes.customerSignature);
          } else {
            CustomDialog.showErrorDialog(
              context,
              message: state.resource.message,
            );
          }
      }
    } else if (state is StartDeliveryState) {
      final resource = state.resource;
      if (resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (resource.state == Result.success) {
        _handleStartDelivery();
      } else if (resource.state == Result.error) {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(
          context,
          message: resource.message,
          onClosed: () => _deliveryBloc.add(const DeliveryResetEvent()),
        );
      }
    } else if (state is StartIncompletedDeliveryState) {
      final resource = state.resource;
      if (resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (resource.state == Result.success) {
        _handleStartDelivery();

        final pkg = state.newPkg;
        if (pkg?.packageStatus == PackageStatus.assigned) {
          _deliveryBloc.continueIncompletedMergedDelivery(pkg!);
        }
      } else if (resource.state == Result.error) {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(
          context,
          message: resource.message,
          onClosed: () => _deliveryBloc.add(const DeliveryResetEvent()),
        );
      }
    } else if (state is DeliveryUpdatedCurShippingOdrState) {
      switch (state.resource.state) {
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
            message: state.resource.message.tr(),
          );
          break;
      }
    } else if (state is ContinueDeliveryState) {
      if (!state.isContinue) {
        _handleAfterDeliveryCompleted();
      }
    } else if (state is DeliveryArrivedShopState) {
      final shopLocation = state.shopLocation;
      if (shopLocation != null) {
        final coor = shopLocation.coordinates;
        LatLng shopLatLng = LatLng(coor[1], coor[0]);
        // _deliveryBloc.shopSymbol = await _tspMapController.addSymbols(
        //   shopLatLng,
        //   ImagePath.waypoint,
        // );
        _deliveryBloc.shopSymbol = await _mapBloc.addSymbols(
          shopLatLng,
          ImagePath.waypoint,
        );
        // _tspMapController.fitCameraToLocation(shopLatLng);
        _mapBloc.fitCameraToLocation(location: shopLatLng);
      }
    } else if (state is DeliveryArrivedShopIncompletedPkgState) {
      final shopLocation = state.shopLocation;
      if (shopLocation != null) {
        final coor = shopLocation.coordinates;
        LatLng shopLatLng = LatLng(coor[1], coor[0]);
        // _deliveryBloc.shopSymbol = await _tspMapController.addSymbols(
        //   shopLatLng,
        //   ImagePath.waypoint,
        // );
        _deliveryBloc.shopSymbol = await _mapBloc.addSymbols(
          shopLatLng,
          ImagePath.waypoint,
        );
        // _tspMapController.fitCameraToLocation(shopLatLng);
        _mapBloc.fitCameraToLocation(location: shopLatLng);
      }
    } else if (state is GetRoutingState) {
      final resource = state.resource;
      if (resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
        await _clearRoute();
      } else if (resource.state == Result.success) {
        CustomDialog.hideLoadingDialog(context);
        await _drawRoute(resource.data);
        // _homeBloc.setTrackingMode(
        //   TrackingMode.navigation,
        //   target: state.destination,
        //   onDistanceThresholdReached: _onArrivedDestination,
        // );
        _mapBloc.setTrackingMode(
          TrackingMode.navigation,
          target: state.destination,
        );
      } else if (resource.state == Result.error) {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(context, message: "error_routing");
      }
    } else if (state is ViewDetailsCombineOrderState) {
      MergePkgsConfirmDialog.show(context);
    } else if (state is DeliveryViewOrderDetailState) {
      NonSequentialDeliveryDialog.show(context, order: state.order);
    } else if (state is DeliveryConfirmedNonSequentialState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          Navigator.pushNamed(context, PathRoutes.customerSignature);
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
      }
    } else if (state is DeliveryCanceledNonSequentialState) {
      Navigator.pushNamed(context, PathRoutes.reportErrorOrder);
    } else if (state is ConfirmCompleteDeliveryState) {
      if (state.resource.state == Result.success) {
        await _removeMarkerAndRouting(geometry: state.resource.data);
      }
    } else if (state is ReturnOrderState) {
      if (state.resource.state == Result.success) {
        await _removeMarkerAndRouting(geometry: state.resource.data);
      }
    } else if (state is DeliveryResetState) {
      await _clearAllRoute();
    } else if (state is DeliveryHubMarkerAddedState) {
      if (_deliveryBloc.hubSymbol != null) {
        // _mapCtrl?.removeSymbol(_deliveryBloc.hubSymbol!);
        _mapBloc.removeSymbol(_deliveryBloc.hubSymbol!);
      }
      // var symbol = await _tspMapController.addSymbols(
      //   state.coordinates,
      //   ImagePath.iconWarehouse,
      // );
      var symbol = await _mapBloc.addSymbols(
        state.coordinates,
        ImagePath.iconWarehouse,
      );
      _deliveryBloc.hubSymbol = symbol;
      // _tspMapController.fitCameraToLocation(state.coordinates);
      _mapBloc.fitCameraToLocation(location: state.coordinates);
    } else if (state is DeliveryDataChangedState) {
      if (state.event == DeliveryDataChangeEvent.hubSymbolChanged &&
          _deliveryBloc.hubSymbol != null) {
        _mapBloc.state.mapCtrl?.onSymbolTapped
          ?..clear()
          ..add((symbol) {
            if (symbol.id == _deliveryBloc.hubSymbol?.id) {
              ReturnOrdersConfirmationDialog.show(
                context,
                onCancelReturningOrders: _cancelReturningOrder,
              );
            }
          });
      }
    } else if (state is AcceptCombinePackageState) {
      final coor = _deliveryBloc.currentPackage!.shop!.coordinates!.coordinates;
      LatLng destination = LatLng(coor[1], coor[0]);
      // _deliveryBloc.shopSymbol = await _tspMapController.addSymbols(
      //   destination,
      //   ImagePath.waypoint,
      // );
      _deliveryBloc.shopSymbol = await _mapBloc.addSymbols(
        destination,
        ImagePath.waypoint,
      );
    } else if (state is DeliveryContinueIncompletedPackageState) {
      _handleContinueIncompletedPackage(state.pkg);
    } else if (state is DeliveryNavigateToTransferedShipperDesState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          // _homeBloc.setTrackingMode(
          //   TrackingMode.navigation,
          //   target: state.resource.data,
          // );
          _mapBloc.setTrackingMode(
            TrackingMode.navigation,
            target: state.resource.data,
          );
          break;
        default:
      }
    } else if (state is DeliveryErrorState) {
      final name = RouteObserverPage.currentRoute;
      if (name == PathRoutes.masterPage) {
        CustomDialog.showErrorDialog(context, message: state.message.tr());
      }
    }
  }

  void _onArrivedDestination() {
    _deliveryBloc.confirmArrived();
  }

  Future<void> _drawRoute(RoutePath? routePath) async {
    SnapToRouteOptimization.reset();
    // await _tspMapController.calculateTspRoute(routePath, context);
    await _mapBloc.calculateTspRoute(routePath);
  }

  Future<void> _clearRoute() {
    // return _tspMapController.clearRoute();
    return _mapBloc.clearRoute();
  }

  void _cancelReturningOrder() {
    _clearRoute();
    // _tspMapController.removeSymbol(_deliveryBloc.hubSymbol!);
    _mapBloc.removeSymbol(_deliveryBloc.hubSymbol!);
    _deliveryBloc.hubSymbol = null;
    _orderManagementBloc.selectedHub = null;
  }

  Future<void> _clearAllRoute() async {
    // await Future.wait([
    //   _tspMapController.clearMap(),
    //   _tspMapController.fitCameraToLocation(
    //     _homeBloc.currentLocation!,
    //     tilt: 0.0,
    //   ),
    // ]);
    await _mapBloc.clearMap();
    _mapBloc.focusMyLocation();
  }

  Future<void> _removeMarkerAndRouting({required LatLng? geometry}) async {
    if (_ordersSymbol.isEmpty || geometry == null) return;
    await _clearRoute();

    Symbol? marker = _ordersSymbol.firstWhereOrNull(
      (e) => e.options.geometry == geometry,
    );
    if (marker == null) return;

    // await _tspMapController.removeSymbol(marker);
    await _mapBloc.removeSymbol(marker);
    _ordersSymbol.remove(marker);
  }

  void _handleStartDelivery() async {
    await _clearAllRoute();
    // final orderCoordinates = _deliveryBloc.orderShippings.map(
    //   (order) => _tspMapController.formatLatLng(order.coordinates!.coordinates),
    // );

    final orderCoordinates =
        _deliveryBloc.orderShippings
            .mapIndexed(
              (index, order) =>
                  _deliveryBloc.waypoints.elementAtOrNull(
                    order.sequenceInRoute,
                  ) ??
                  _mapBloc.formatLatLng(order.coordinates!.coordinates),
            )
            .toList();

    _ordersSymbol.clear();
    for (int i = 0; i < orderCoordinates.length; i++) {
      // final symbol = await _tspMapController.createDeliveryMarker(
      //   index: i,
      //   geometry: orderCoordinates.elementAt(i),
      // );
      final symbol = await _mapBloc.createDeliveryMarker(
        index: i,
        geometry: orderCoordinates.elementAt(i),
      );
      _ordersSymbol.add(symbol);
    }

    _mapBloc.state.mapCtrl?.onSymbolTapped
      ?..clear()
      ..add(_deliveryBloc.addDeliveryMarkerTap);

    // _homeBloc.setTrackingMode(
    //   TrackingMode.navigation,
    //   target: orderCoordinates.first,
    //   onDistanceThresholdReached: _onArrivedDestination,
    // );
    _mapBloc.setTrackingMode(
      TrackingMode.navigation,
      target: orderCoordinates.first,
    );
  }

  void _handleAfterDeliveryCompleted() {
    Future.delayed(Durations.long2).then((_) => _paymentBloc.refreshWallet());
    // _homeBloc.setTrackingMode(TrackingMode.idle);
    _mapBloc.setTrackingMode(TrackingMode.idle);

    ConfettiOverlayEffect.show(context);
    CustomDialog.showSuccessDialog(
      context,
      title: "complete",
      message: "delivery_completed_description",
      onClosed: () async {
        // await Future.delayed(const Duration(seconds: 1), () {
        //   int codAmount = _paymentBloc.codAccount?.balance ?? 0;
        //   if (codAmount <= Constant.limitCodAmount || !mounted) return;
        //   CustomDialog.showAlertDialog(
        //     context,
        //     message: "notification_limit_cod_amount",
        //   );
        // });
      },
    );
  }

  void _handleStartPickUpOrders() async {
    Symbol? pickUpPkgMarker = _deliveryBloc.shopSymbol;
    if (pickUpPkgMarker != null) {
      // _tspMapController.removeSymbol(pickUpPkgMarker);
      _mapBloc.removeSymbol(pickUpPkgMarker);
    }
    LatLng destination = _deliveryBloc.packageResult!.shopCoor!;
    // _deliveryBloc.shopSymbol = await _tspMapController.addSymbols(
    //   destination,
    //   ImagePath.waypoint,
    // );
    _deliveryBloc.shopSymbol = await _mapBloc.addSymbols(
      destination,
      ImagePath.waypoint,
    );
    // _homeBloc.setTrackingMode(
    //   TrackingMode.navigation,
    //   target: destination,
    //   onDistanceThresholdReached: _onArrivedDestination,
    // );
    _mapBloc.setTrackingMode(TrackingMode.navigation, target: destination);
  }

  void _handleContinueIncompletedPackage(ExistedPackageResponse existedPkg) {
    _pkgAssignmentBloc.connectSocket();
    if (existedPkg.data.isEmpty) {
      _pkgAssignmentBloc.notifyPkgNotSelected();
      return;
    }

    final pkg = existedPkg.data[0];

    switch (existedPkg.state) {
      case ExistedPkgStatus.assigned:
        _pkgAssignmentBloc.notifyPkgSelected(pkg.id);
        _deliveryBloc.pickupPackage(pkg.id);
        break;
      case ExistedPkgStatus.pickUpPending:
        _deliveryBloc.handlePickupPending(pkg);
      case ExistedPkgStatus.readyToDeliver:
        final combinePackageResult =
            existedPkg.data.length > 1 ? existedPkg.data.last : null;

        _deliveryBloc.handleDeliveryArrivedShop(combinePackageResult ?? pkg);
        break;
      case ExistedPkgStatus.inTransit:
        final newPkg = existedPkg.data.length > 1 ? existedPkg.data.last : null;

        if (newPkg != null && _pkgAssignmentBloc.isProgressAssigned) {
          _pkgAssignmentBloc.notifyPkgSelected(newPkg.id);
        }

        _deliveryBloc.startIncompletedDelivery(originPkg: pkg, newPkg: newPkg);

        break;
      case ExistedPkgStatus.takeOverPending:
        CustomDialog.showAlertDialog(
          context,
          message: "take_over_pending_mess".tr(),
          title: "SoS",
          closeText: "yes",
          onClosed: () {
            _deliveryBloc.pickupPackage(pkg.id);
          },
        );
        break;
    }
  }
}

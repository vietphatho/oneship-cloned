import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/error_code.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/const/package_enum.dart';
import 'package:oneship_mobile/features/delivery/data/models/lat_lng_model.dart';
import 'package:oneship_mobile/features/delivery/data/models/request/request_complete_delivery.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/fail_reasons.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/package.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/route_path.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/transfered_shipper_info_response.dart';
import 'package:oneship_mobile/features/delivery/domain/repository/delivery_repository.dart';
import 'package:oneship_mobile/features/delivery/domain/usecases/drop_pkg_use_case.dart';
import 'package:oneship_mobile/features/delivery/domain/usecases/get_current_location_use_case.dart';
import 'package:oneship_mobile/features/delivery/domain/usecases/get_delivery_distance_limit_use_case.dart';
import 'package:oneship_mobile/features/delivery/domain/usecases/open_google_map_use_case.dart';
import 'package:oneship_mobile/features/delivery/domain/usecases/track_delivery_calling_use_case.dart';
import 'package:oneship_mobile/features/delivery/domain/usecases/update_odr_shipping_status_use_case.dart';
import 'package:oneship_mobile/features/delivery/domain/usecases/validate_arrived_destination_use_case.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_event.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class DeliveryBloc extends Bloc<DeliveryEvent, DeliveryState> {
  final DeliveryRepository _repository;
  final TrackDeliveryCallingUseCase _trackDeliveryCallingUseCase;
  final GetDeliveryDistanceLimitUseCase _getDeliveryDistanceLimitUseCase;
  final ValidateArrivedDestinationUseCase _validateArrivedDestinationUseCase;
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;
  final UpdateOdrShippingStatusUseCase _updateOdrShippingStatusUseCase;
  final OpenGoogleMapUseCase _openGoogleMapUseCase;
  final DropPkgUseCase _dropPkgUseCase;

  DeliveryBloc(
    this._repository,
    this._trackDeliveryCallingUseCase,
    this._getDeliveryDistanceLimitUseCase,
    this._validateArrivedDestinationUseCase,
    this._getCurrentLocationUseCase,
    this._updateOdrShippingStatusUseCase,
    this._openGoogleMapUseCase,
    this._dropPkgUseCase,
  ) : super(const DeliveryInitState()) {
    //===== RESET EVENT =====
    on<DeliveryResetEvent>(_resetEvent);

    on<PickupPackageEvent>(_pickupPackageEvent);
    on<PickupIncomingPackageEvent>(_onPickUpIncompletedPkgEvent);

    //===== CONFIRM RECEIVED PACKAGE FROM SHOP =====
    on<ConfirmArrivedAtShopEvent>(_confirmArrivedAtShop);
    on<DeliveryDataChangeEvent>(_onDataChangedEvent);
    on<DeliveryErrorEvent>(_onError);
    on<DeliveryConfirmReceiveOrdersEvent>(_onConfirmReceiveOrdersEvent);
    on<DeliveryConfirmTakeOverEvent>(_onConfirmTakeOverEvent);
    //===== CONFIRM RECEIVED PACKAGE FROM SHOP =====

    //===== START DELIVERY & CONFIRM COMPLETED DELIVERY =====
    on<StartDeliveryEvent>(_startDelivery);
    on<StartIncompletedDeliveryEvent>(_onStartIncompletedDeliveryEvent);
    on<ConfirmArrivedAtDeliveryEvent>(_confirmArrivedAtDelivery);
    on<ConfirmCompleteDeliveryEvent>(_onConfirmCompleteDelivery);
    on<ContinueDeliveryEvent>(_continueDelivery);
    on<DeliveryUpdateCurrentShippingOdrEvent>(_onUpdateCurShippingOdrEvent);
    on<DeliveryUpdateShippingOdrEvent>(_onUpdateShippingOrdEvent);
    on<DeliveryViewOrderDetailEvent>(_onViewOrderDetailEvent);
    on<DeliveryConfirmNonSequentialEvent>(_onConfirmNonSequentialEvent);
    on<DeliveryCancelNonSequentialEvent>(_onCancelNonSequentialEvent);
    on<DeliveryArrivedShopExistedPkgEvent>(_onArrivedShopIncompletedPkgEvent);
    on<DeliveryContinueIncompletedMergedPkgEvent>(
      _onContinueIncompletedMergedPkgEvent,
    );
    on<DeliveryNavigateToTransferedShipperDesEvent>(
      _onNavigateToTransferedShipperEvent,
    );
    //===== START DELIVERY & CONFIRM COMPLETED DELIVERY =====

    //===== ACTIVE PACKAGE =====
    on<AcceptActivePackageEvent>(_acceptActivePackage);
    //===== ACTIVE PACKAGE =====

    //===== COMBINE ORDER =====
    on<ViewDetailsCombineOrderEvent>(_viewDetailsCombineOrder);
    on<AcceptCombinePackageEvent>(_acceptCombinePackage);
    //===== COMBINE ORDER =====

    //===== RETURN ORDER =====
    on<ReturnOrderEvent>(_returnOrder);
    on<GetFailedOrdersHistory>(_getFailedOrdersHistory);
    on<DeliveryAddHubMarkerEvent>(_onHubMarkerAdded);
    on<GetDeliveryFailReasonEvent>(_getDeliverFailReason);
    //===== RETURN ORDER =====

    on<GetRoutingEvent>(_getRoutingEvent);
    on<DeliveryTrackCallingEvent>(_onTrackCallingEvent);
    on<DeliveryDropPkgEvent>(_onDropPkgEvent);
  }

  TspMapController _tspMapCtrl = getIt.get();

  bool _hasCombinePackage = false;
  bool get hasCombinePackage => _hasCombinePackage;

  NavigationType? _navigationType;
  NavigationType? get navigationType => _navigationType;

  Symbol? _shopSymbol;
  Symbol? get shopSymbol => _shopSymbol;
  set shopSymbol(Symbol? value) {
    _shopSymbol = value;
    add(
      DeliveryDataChangeEvent(DeliveryDataChangeEvent.shopSymbolChanged, value),
    );
  }

  Symbol? _hubSymbol;
  Symbol? get hubSymbol => _hubSymbol;
  set hubSymbol(Symbol? value) {
    _hubSymbol = value;
    if (value == null) {
      _setNavigationType(NavigationType.delivery);
    }
    add(
      DeliveryDataChangeEvent(DeliveryDataChangeEvent.hubSymbolChanged, value),
    );
  }

  /// Current progressing package
  AssignedPackage? _currentPackage;
  AssignedPackage? get currentPackage => _currentPackage;
  set currentPackage(AssignedPackage? pkg) => _currentPackage = pkg;

  PackageStatus _packageStatus = PackageStatus.pending;
  PackageStatus get packageStatus => _packageStatus;

  String? _packageId;
  String? get packageId => _packageId;

  String get maskedPackageId =>
      packageId == null
          ? ""
          : "*****${packageId?.substring(packageId!.length - 5)}";

  String? getDestinationAddr() {
    if (_packageStatus.isInPickup) {
      return _packageResult?.shop?.fullAddress;
    } else if (_packageStatus.isInDelivery) {
      if (_currentOrder?.lastDeliveryStatus ==
          OrderStatus.canceled.enumFromServer) {
        return _currentOrder?.shopFullAddress ?? _currentOrder?.fullAddress;
      }
      return _currentOrder?.fullAddress;
    } else {
      return "";
    }
  }

  bool get isInNavigationProgress =>
      _orderShippings.any((order) => order.orderStatus.isInDeliveryProcess);
  bool get canShowNavigationInfo =>
      _packageStatus.hasPackage || _transferedInfo != null;

  List<OrderModel> _orderShippings = [];
  List<OrderModel> get orderShippings =>
      _orderShippings
          .where(
            (order) =>
                ![
                  OrderStatus.canceled,
                  OrderStatus.delayed,
                  OrderStatus.delivered,
                  OrderStatus.unknown,
                ].contains(order.orderStatus),
          )
          .toList();

  List<LatLng> get waypoints =>
      _packageResult?.tspRoute?.snappedWaypoint?.coordinatesInLatLong ?? [];

  List<OrderModel> _canceledOrders = [];
  List<OrderModel> get canceledOrders => _canceledOrders;
  // _orderShippings
  //     .where((order) => order.orderStatus.isCancelledOrReturned)
  //     .toList();

  OrderModel? _currentOrder;
  OrderModel? get currentOrder => _currentOrder;

  OrderModel? _closestOrder;
  OrderModel? get closestOrder => _closestOrder;

  String _signaturePath = "";
  String get path => _signaturePath;

  List<FailReasons> _failReasons = [];
  List<FailReasons> get failReasons => _failReasons;

  Package? _packageResult;
  Package? get packageResult => _packageResult;

  int _totalOrderQuantity = 0;
  int get totalOrderQuantity => _totalOrderQuantity;

  int? _mergeLimitSequence;

  TransferedShipperInfo? _transferedInfo;
  TransferedShipperInfo? get transferedInfo => _transferedInfo;

  //===== RESET EVENT =====
  void _resetEvent(DeliveryResetEvent event, Emitter emit) {
    _currentPackage = null;
    _packageResult = null;
    _packageStatus = PackageStatus.pending;
    _packageId = null;
    _currentOrder = null;
    _hasCombinePackage = false;
    emit(const DeliveryResetState());
  }
  //===== RESET EVENT =====

  Future<void> _pickupPackageEvent(
    PickupPackageEvent event,
    Emitter emit,
  ) async {
    emit(PickupPackageState(Resource.loading()));
    _setNavigationType(NavigationType.delivery);

    var latLng = await _getCurrentLocationUseCase.getAndParseToModel();
    final response = await _repository.pickupPackage(event.packageId, latLng!);
    AppLogger().log(
      "pick up package at shop",
      detail: "id: ${event.packageId}; coordinates: $latLng",
    );
    if (response.state == Result.success) {
      _hasCombinePackage = false;
      await _getShipperRuntimeState();
    } else {
      emit(PickupPackageState(response));
    }
  }

  FutureOr<void> _onPickUpIncompletedPkgEvent(
    PickupIncomingPackageEvent event,
    Emitter<DeliveryState> emit,
  ) {
    _acceptPackageResult(event.pkg);

    LatLng destination = event.pkg.shopCoor!;
    _getRouting(destination);
    emit(PickupIncompletedPackageState(Resource.success(null)));
  }

  //===== PACKAGE ASSIGNED =====

  FutureOr<void> _onDataChangedEvent(
    DeliveryDataChangeEvent event,
    Emitter<DeliveryState> emit,
  ) {
    emit(DeliveryDataChangedState(event.event, event.data));
  }

  FutureOr<void> _onConfirmReceiveOrdersEvent(
    DeliveryConfirmReceiveOrdersEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(DeliveryConfirmReceiveOrdersState(Resource.loading()));
    final response = await _repository.confirmReceiveOrders(
      _packageId!,
      pickUpImages: event.pickUpOrderImages,
    );
    if (response.state == Result.success) {
      _packageStatus = PackageStatus.completedPickup;
    }
    emit(DeliveryConfirmReceiveOrdersState(response));
  }

  FutureOr<void> _onConfirmTakeOverEvent(
    DeliveryConfirmTakeOverEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(DeliveryConfirmTakeOverState(Resource.loading()));
    final response = await _repository.confirmTakeOver(
      transferId: _transferedInfo!.transferId!,
      imgs: event.imgs,
    );
    if (response.state == Result.success) {
      _transferedInfo = null;
    }
    emit(DeliveryConfirmTakeOverState(response));
  }

  Future<void> _confirmArrivedAtShop(
    ConfirmArrivedAtShopEvent event,
    Emitter emit,
  ) async {
    emit(ConfirmArrivedState(Resource.loading()));

    var curLocation = await _getCurrentLocationUseCase.getAndParseToModel();
    if (kDebugMode) {
      LatLng? shopCoor = _currentPackage?.shop?.coordinates?.latLng;
      if (shopCoor != null) {
        curLocation = LatLngModel.fromLatLng(shopCoor);
      }
    }

    final response = await _repository.confirmArrivedAtShop(
      _packageId!,
      curLocation!,
    );
    if (response.state == Result.success) {
      _packageStatus = PackageStatus.arrivedShop;
    }
    emit(ConfirmArrivedState(response));
    LocationManager.updateTotalDistanceAndDuration();
  }

  FutureOr<void> _onError(
    DeliveryErrorEvent event,
    Emitter<DeliveryState> emit,
  ) {
    emit(DeliveryErrorState(event.message));
  }

  void error(String message) {
    add(DeliveryErrorEvent(message));
  }

  //===== CONFIRM RECEIVED PACKAGE FROM SHOP =====

  //===== START DELIVERY & CONFIRM COMPLETED DELIVERY =====
  Future<void> _startDelivery(StartDeliveryEvent event, Emitter emit) async {
    emit(StartDeliveryState(Resource.loading()));
    final response = await _repository.startDelivery(event.packageId);
    AppLogger().log("start delivery", detail: event.packageId);
    if (response.state == Result.success) {
      await _getShipperRuntimeState();
    } else {
      emit(StartDeliveryState(response));
    }
  }

  FutureOr<void> _onStartIncompletedDeliveryEvent(
    StartIncompletedDeliveryEvent event,
    Emitter<DeliveryState> emit,
  ) {
    if (!_packageStatus.isInDelivery) {
      _acceptPackageResult(event.pkg);
      emit(
        StartIncompletedDeliveryState(
          Resource.success(null),
          newPkg: event.newPkg,
        ),
      );
    } else if (event.newPkg != null) {
      add(DeliveryContinueIncompletedMergedPkgEvent(event.newPkg!));
    }
  }

  Future<void> _confirmArrivedAtDelivery(
    ConfirmArrivedAtDeliveryEvent event,
    Emitter emit,
  ) async {
    emit(ConfirmArrivedState(Resource.loading()));

    var curLocation = await _getCurrentLocationUseCase.getAndParseToModel();
    var curOrderCoor = _currentOrder?.coordinates?.latLng;
    var curOrderCoorInCustomModel = LatLngModel.fromLatLng(curOrderCoor!);

    // get limit distance
    var fullAddress = _currentOrder?.fullAddress ?? "";
    final limitDistance = _getDeliveryDistanceLimitUseCase.call(fullAddress);

    // validate arrived destination
    final hasArrived = await _validateArrivedDestinationUseCase.call(
      limit: limitDistance.toInt(),
    );

    if (!hasArrived && !kDebugMode) {
      var error = Resource.error("warning_not_arrived", 0);
      emit(ConfirmArrivedState(error));
      return;
    }

    final response = await _repository.confirmArrivedAtDelivery(
      packageId: _packageId!,
      orderId: _currentOrder!.orderId!,
      latLng: kDebugMode ? curOrderCoorInCustomModel : curLocation!,
    );

    if (response.state == Result.success) {
      _packageStatus = PackageStatus.arrivedDelivery;
      LocationManager.updateTotalDistanceAndDuration();
    }
    emit(ConfirmArrivedState(response));
  }

  Future<void> _onConfirmCompleteDelivery(
    ConfirmCompleteDeliveryEvent event,
    Emitter emit,
  ) async {
    emit(ConfirmCompleteDeliveryState(Resource.loading()));
    LatLng? newPosition = await _getCurrentLocationUseCase.get(
      accuracy: LocationAccuracy.best,
    );
    LatLng latLng =
        kDebugMode
            ? (_currentOrder?.coordinates?.latLng ?? const LatLng(0, 0))
            : newPosition!;

    RequestCompleteDelivery request = RequestCompleteDelivery(
      packageId: _packageId,
      orderId: _currentOrder!.orderId,
      status: OrderStatus.delivered.enumFromServer,
      recipientName: _currentOrder!.customerName,
      recipientPhone: _currentOrder!.phone,
      deliveryAddress: _currentOrder!.fullAddress,
      codAmount: _currentOrder!.collectAmount!,
      files: [_signaturePath, ...event.pickUpOrderImages],
      latitude: latLng.latitude,
      longitude: latLng.longitude,
    );
    final response = await _repository.confirmCompleteDelivery(request);

    if (response.state == Result.success) {
      _updateOrderStatus(OrderStatus.delivered, _currentOrder!.orderId!);
      _packageStatus = PackageStatus.completedDelivery;

      final destinationCoor = waypoints.elementAtOrNull(
        _currentOrder!.sequenceInRoute,
      );

      emit(
        ConfirmCompleteDeliveryState(
          Resource.success(
            destinationCoor ?? _currentOrder!.coordinates!.latLng!,
          ),
          ordId: _currentOrder?.orderId,
        ),
      );
    } else {
      emit(
        ConfirmCompleteDeliveryState(
          Resource.error(response.message, response.statusCode),
        ),
      );
    }
  }

  Future<void> _onUpdateCurShippingOdrEvent(
    DeliveryUpdateCurrentShippingOdrEvent event,
    Emitter emit,
  ) async {
    _currentOrder =
        _orderShippings.firstWhereOrNull(
          (order) => order.orderStatus.isInDeliveryProcess,
        ) ??
        _orderShippings.firstOrNull;

    if (_currentOrder == null) {
      error("current_order_shipping_not_found");
      return;
    }

    LatLng destination =
        waypoints.elementAtOrNull(_currentOrder!.sequenceInRoute) ??
        _currentOrder!.coordinates!.latLng!;

    emit(
      DeliveryUpdatedCurShippingOdrState(
        Resource.loading(),
        destination: destination,
      ),
    );

    final res = await _updateOdrShippingStatusUseCase(
      pkgId: _packageId!,
      odrId: _currentOrder!.orderId!,
      curOdrStatus: _currentOrder?.orderStatus,
    );
    emit(DeliveryUpdatedCurShippingOdrState(res, destination: destination));

    if (res.state == Result.success) {
      _packageStatus = PackageStatus.delivering;
      _getRouting(destination);
      _updateOrderStatus(OrderStatus.shipping, _currentOrder!.orderId!);
    }
  }

  FutureOr<void> _onUpdateShippingOrdEvent(
    DeliveryUpdateShippingOdrEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    OrderModel ord = event.order;

    LatLng destination =
        waypoints.elementAtOrNull(ord.sequenceInRoute) ??
        ord.coordinates!.latLng!;

    emit(
      DeliveryUpdatedCurShippingOdrState(
        Resource.loading(),
        destination: destination,
      ),
    );

    final res = await _updateOdrShippingStatusUseCase(
      pkgId: _packageId!,
      odrId: ord.orderId!,
      curOdrStatus: ord.orderStatus,
    );
    emit(DeliveryUpdatedCurShippingOdrState(res, destination: destination));

    if (res.state == Result.success) {
      _packageStatus = PackageStatus.delivering;
      _getRouting(destination);
      _updateOrderStatus(OrderStatus.shipping, ord.orderId!);
    }
  }

  void _getRouting(LatLng destination) {
    add(GetRoutingEvent(destination));
  }

  void _continueDelivery(ContinueDeliveryEvent event, Emitter emit) {
    if (!event.isContinue) {
      _setNavigationType(null);
    }
    emit(ContinueDeliveryState(event.isContinue));
  }

  void _setNavigationType(NavigationType? type) {
    _navigationType = type;
    add(
      DeliveryDataChangeEvent(
        DeliveryDataChangeEvent.navigationTypeChanged,
        _navigationType,
      ),
    );
  }

  //===== ACTIVE PACKAGE =====

  Future<void> refreshExistedPkgData({bool isWaitingApproval = true}) async {
    if (isWaitingApproval) {
      await _getShipperRuntimeState();
    }
  }

  Future<void> _getShipperRuntimeState() async {
    final response = await _repository.getShipperActivePackage();
    if (response.data != null) {
      handlePackageExist(response.data!);
    }
  }

  void _acceptActivePackage(AcceptActivePackageEvent event, Emitter emit) {
    if (event.packageDataExists.state == ExistedPkgStatus.inTransit) {
      _mergeLimitSequence = event.packageDataExists.mergeLimitSequence;
    }

    emit(DeliveryContinueIncompletedPackageState(event.packageDataExists));
  }

  void handlePickupPending(Package packageResult) {
    add(PickupIncomingPackageEvent(packageResult));
  }

  FutureOr<void> _onArrivedShopIncompletedPkgEvent(
    DeliveryArrivedShopExistedPkgEvent event,
    Emitter<DeliveryState> emit,
  ) {
    // nếu là status CONFIRMED_PICKUP thì gọi start delivery
    if (event.pkg.packageStatus == PackageStatus.completedPickup) {
      startDelivery(event.pkg.id);
    } else {
      _acceptPackageResult(event.pkg);

      LatLng destination = event.pkg.shopCoor!;
      _getRouting(destination);
      emit(DeliveryArrivedShopIncompletedPkgState(event.pkg.shop?.coordinates));
    }
  }

  void handleDeliveryArrivedShop(Package pkg) {
    add(DeliveryArrivedShopExistedPkgEvent(pkg));
  }

  FutureOr<void> _onContinueIncompletedMergedPkgEvent(
    DeliveryContinueIncompletedMergedPkgEvent event,
    Emitter<DeliveryState> emit,
  ) {
    //hiện marker shop cho túi hàng mới
    if (event.mergedPkg.packageData != null) {
      _currentPackage = event.mergedPkg.packageData;
      _hasCombinePackage = true;

      //gán đơn hàng gần nhất với túi hàng gộp
      if (_mergeLimitSequence != null) {
        _closestOrder = orderShippings.singleWhere(
          (order) => order.sequenceInRoute == _mergeLimitSequence,
        );
      }
    }

    final shopLocation = event.mergedPkg.shop?.coordinates;
    emit(DeliveryArrivedShopState(shopLocation));
  }

  //===== ACTIVE PACKAGE =====

  void _viewDetailsCombineOrder(
    ViewDetailsCombineOrderEvent event,
    Emitter emit,
  ) {
    emit(const ViewDetailsCombineOrderState());
  }

  void _acceptCombinePackage(AcceptCombinePackageEvent event, Emitter emit) {
    _hasCombinePackage = true;
    emit(const AcceptCombinePackageState());
  }

  FutureOr<void> _onViewOrderDetailEvent(
    DeliveryViewOrderDetailEvent event,
    Emitter<DeliveryState> emit,
  ) {
    emit(DeliveryViewOrderDetailState(event.order));
  }

  FutureOr<void> _onConfirmNonSequentialEvent(
    DeliveryConfirmNonSequentialEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    final desLocation = event.order.coordinates?.latLng;
    final getCurLocationResult = await _getCurrentLocationUseCase.get();
    final currentLocation = kDebugMode ? desLocation : getCurLocationResult;

    if (currentLocation == null || desLocation == null) return null;

    emit(DeliveryConfirmedNonSequentialState(Resource.loading()));

    final bool isArrived = _validateArrivedDestinationUseCase.validate(
      desCoor: desLocation,
      curCoor: currentLocation,
    );

    // Nếu đã đến nơi
    if (isArrived) {
      // Nếu trạng thái đơn là packed thì cập nhật shipping status
      if (event.order.orderStatus == OrderStatus.packed) {
        final response = await _updateOdrShippingStatusUseCase.call(
          pkgId: _packageId!,
          odrId: event.order.orderId!,
          curOdrStatus: event.order.orderStatus,
        );

        if (response.state != Result.success) {
          emit(DeliveryConfirmedNonSequentialState(response));
          return;
        }
        _updateOrderStatus(OrderStatus.shipping, event.order.orderId!);
      }

      // Xác nhận đã đến điểm giao hàng
      final coor = LatLngModel(
        latitude: currentLocation.latitude,
        longitude: currentLocation.longitude,
      );
      final response = await _repository.confirmArrivedAtDelivery(
        packageId: _packageId!,
        orderId: event.order.orderId!,
        latLng: coor,
      );

      if (response.state == Result.success ||
          (response.state == Result.error &&
              response.errorCode == ErrorCodeEnum.package079.key)) {
        _packageStatus = PackageStatus.arrivedDelivery;
        LocationManager.updateTotalDistanceAndDuration();
        emit(
          DeliveryConfirmedNonSequentialState(Resource.success(event.order)),
        );
      } else {
        emit(DeliveryConfirmedNonSequentialState(response));
      }
    } else {
      var error = Resource.error(
        "error_code.shipper.not_reach_delivery_destination",
        0,
      );
      emit(DeliveryConfirmedNonSequentialState(error));
    }
  }

  FutureOr<void> _onCancelNonSequentialEvent(
    DeliveryCancelNonSequentialEvent event,
    Emitter<DeliveryState> emit,
  ) {
    emit(const DeliveryCanceledNonSequentialState());
  }

  FutureOr<void> _onNavigateToTransferedShipperEvent(
    DeliveryNavigateToTransferedShipperDesEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(DeliveryNavigateToTransferedShipperDesState(Resource.loading()));
    _transferedInfo = event.transferedShipperInfo;
    var destination = _transferedInfo!.latLng!;
    _setNavigationType(NavigationType.takeOver);

    if (_shopSymbol != null) {
      _tspMapCtrl.removeSymbol(_shopSymbol!);
    }

    _shopSymbol = await _tspMapCtrl.addSymbols(destination, ImagePath.waypoint);
    _getRouting(destination);
    // _tspMapCtrl.fitCameraToLocation(destination);
    emit(
      DeliveryNavigateToTransferedShipperDesState(
        Resource.success(destination),
      ),
    );
  }

  //===== START DELIVERY & CONFIRM COMPLETED DELIVERY =====

  //===== RETURN ORDER =====
  Future<void> _returnOrder(ReturnOrderEvent event, Emitter emit) async {
    emit(ReturnOrderState(Resource.loading()));
    LatLng? newPosition = await _getCurrentLocationUseCase.get(
      accuracy: LocationAccuracy.best,
    );
    LatLng? orderCoor = _currentOrder?.coordinates?.latLng;

    RequestCompleteDelivery request = RequestCompleteDelivery(
      packageId: _packageId,
      orderId: _currentOrder!.orderId,
      status: event.reasonType.enumFromServer,
      failureReason: event.reasonId,
      recipientName: _currentOrder!.customerName,
      deliveryAddress: _currentOrder!.fullAddress,
      files: event.pickUpOrderImages,
      latitude: kDebugMode ? orderCoor?.latitude : newPosition!.latitude,
      longitude: kDebugMode ? orderCoor?.longitude : newPosition!.longitude,
    );
    final response = await _repository.confirmCompleteDelivery(request);

    if (response.state == Result.success && orderCoor != null) {
      _updateOrderStatus(event.reasonType, _currentOrder!.orderId!);
      emit(
        ReturnOrderState(
          Resource.success(orderCoor),
          ordId: _currentOrder?.orderId,
        ),
      );
    } else {
      emit(
        ReturnOrderState(
          Resource.error(
            response.message,
            response.statusCode,
            errorCode: response.errorCode,
          ),
        ),
      );
    }
  }

  Future<void> _getFailedOrdersHistory(
    GetFailedOrdersHistory event,
    Emitter emit,
  ) async {
    String userId = getIt<UserManager>().currentUser!.id!;
    final response = await _repository.getFailedOrdersHistory(userId);
    if (response.state == Result.success && response.data != null) {
      final cancelledOrders =
          List.from(
            response.data["orders"],
          ).map((order) => OrderModel.fromJson(order)).toList();
      // _orderShippings
      //   ..removeWhere((order) => order.orderStatus.isCancelledOrReturned)
      //   ..addAll(cancelledOrders);
      _canceledOrders = cancelledOrders;
    }
    emit(const GetFailedOrdersHistoryState());
  }

  FutureOr<void> _onHubMarkerAdded(
    DeliveryAddHubMarkerEvent event,
    Emitter<DeliveryState> emit,
  ) {
    emit(DeliveryHubMarkerAddedState(event.coordinates));
  }

  Future<void> _getDeliverFailReason(
    GetDeliveryFailReasonEvent event,
    Emitter emit,
  ) async {
    final response = await _repository.getDeliveryFailReason();
    _failReasons = response.data ?? [];
  }

  FutureOr<void> _onTrackCallingEvent(
    DeliveryTrackCallingEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    await _trackDeliveryCallingUseCase.call(
      pkgId: _packageId!,
      ordId: event.odrId,
    );

    emit(const DeliveryTrackCallingState());
  }

  FutureOr<void> _onDropPkgEvent(
    DeliveryDropPkgEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(DeliveryDropPkgState(Resource.loading()));
    final response = await _dropPkgUseCase.call(event.pkgId);
    emit(DeliveryDropPkgState(response));
  }

  //===== RETURN ORDER =====

  Future<void> _getRoutingEvent(GetRoutingEvent event, Emitter emit) async {
    emit(GetRoutingState(Resource.loading()));
    LatLng? currentLocation = await _getCurrentLocationUseCase.get();
    final points = {
      "points": [
        [currentLocation!.longitude, currentLocation.latitude],
        [event.destination.longitude, event.destination.latitude],
      ],
    };
    final response = await _repository.getRouting(points);
    if (response.state == Result.success) {
      LocationManager.updateTargetLatLng(event.destination);
    }
    emit(GetRoutingState(response, destination: event.destination));
  }

  //===== HANDLE EVENT =====

  void confirmReceiveOrders(List<String> pickUpOrderImages) {
    if (_packageStatus.isInPickup) {
      add(DeliveryConfirmReceiveOrdersEvent(pickUpOrderImages));
    } else if (_packageStatus.isInDelivery) {
      add(ConfirmCompleteDeliveryEvent(pickUpOrderImages));
    }
  }

  void confirmArrived([LatLng? latLng]) {
    if (_packageStatus.isArrived) return;

    if (_packageStatus.isInPickup) {
      add(const ConfirmArrivedAtShopEvent());
    } else if (_packageStatus.isInDelivery) {
      add(const ConfirmArrivedAtDeliveryEvent());
    }
  }

  void startDelivery(String packageId) {
    add(StartDeliveryEvent(packageId));
  }

  void continueDelivery() {
    bool hasMoreOrders = _orderShippings.any(
      (order) => order.orderStatus.isInDeliveryProcess,
    );
    if (hasMoreOrders) {
      if (_hasCombinePackage &&
          _closestOrder!.orderId == _currentOrder?.orderId) {
        pickupPackage(_currentPackage!.id!);
      } else {
        add(const DeliveryUpdateCurrentShippingOdrEvent());
      }
      add(const ContinueDeliveryEvent(true));
      return;
    }

    _packageStatus = PackageStatus.pending;
    if (_hasCombinePackage) {
      add(const ViewDetailsCombineOrderEvent());
    } else {
      add(const DeliveryResetEvent());
      add(const ContinueDeliveryEvent(false));
    }
  }

  void _acceptPackageResult(Package packageResult) {
    _hasCombinePackage = false;
    _currentPackage = packageResult.packageData;
    _packageResult = packageResult;
    _packageId = packageResult.id;
    _packageStatus = packageResult.packageStatus;
    if (_packageStatus.isInDelivery) {
      _totalOrderQuantity = packageResult.orders.length;
      _orderShippings
        ..removeWhere((order) => order.orderStatus.isInDeliveryProcess)
        ..addAll(packageResult.orders);
      add(const DeliveryUpdateCurrentShippingOdrEvent());
    }
  }

  void fetchCanceledOrders() {
    add(const GetFailedOrdersHistory());
  }

  void checkActivePackage() {
    add(const GetFailedOrdersHistory());
    add(const GetDeliveryFailReasonEvent());
  }

  void confirmReturnOrder(
    String reasonId,
    List<String> pickUpOrderImages,
    OrderStatus reasonType,
  ) {
    add(ReturnOrderEvent(reasonId, pickUpOrderImages, reasonType));
  }

  void _updateOrderStatus(OrderStatus status, String orderId) {
    List<OrderModel> updatedOrders = List.from(_orderShippings);
    _orderShippings =
        updatedOrders.map((order) {
          if (order.orderId == orderId) {
            return order.copyWith(status: status.enumFromServer);
          }
          return order;
        }).toList();
  }

  void resetDelivery() {
    add(const DeliveryResetEvent());
  }

  void addHubMarker(LatLng coordinates) {
    _setNavigationType(NavigationType.returnToHub);
    _getRouting(coordinates);
    add(DeliveryAddHubMarkerEvent(coordinates));
  }

  void continueRouteAfterReturnedHub() {
    if (!isInNavigationProgress || _packageResult == null) return;
    if (_packageStatus.hasPackage) {
      _acceptPackageResult(_packageResult!);
    }
  }

  void setSignaturePath(String path) {
    _signaturePath = path;
  }

  void pickupPackage(String packageId) {
    add(PickupPackageEvent(packageId));
  }

  void acceptCombinePackage() async {
    add(const AcceptCombinePackageEvent());
  }

  void handlePackageExist(ExistedPackageResponse data) {
    _setNavigationType(NavigationType.delivery);
    add(AcceptActivePackageEvent(data));
  }

  void handlePackageSelected(String packageId) {
    if (_packageStatus.isInDelivery) {
      _getShipperRuntimeState();
    } else if (_packageStatus != PackageStatus.pickup) {
      pickupPackage(packageId);
    }
  }

  void startIncompletedDelivery({required Package originPkg, Package? newPkg}) {
    add(StartIncompletedDeliveryEvent(originPkg, newPkg: newPkg));
  }

  void continueIncompletedMergedDelivery(Package pkg) {
    add(DeliveryContinueIncompletedMergedPkgEvent(pkg));
  }

  // void viewOrderDetail(OrderModel order) {
  //   add(DeliveryViewOrderDetailEvent(order));
  // }

  void addDeliveryMarkerTap(Symbol symbol) {
    final tappedOrder = orderShippings.firstWhereIndexedOrNull(
      (i, order) =>
          (waypoints.elementAtOrNull(order.sequenceInRoute) ??
              order.coordinates?.latLng) ==
          symbol.options.geometry,
    );

    if (tappedOrder != null) {
      add(DeliveryViewOrderDetailEvent(tappedOrder));
    }
  }

  void drawNonSequentialRouting(OrderModel order) {
    _currentOrder = order;
    add(
      const DeliveryDataChangeEvent(
        DeliveryDataChangeEvent.currentOrderChanged,
      ),
    );
    // add(GetRoutingEvent(order.coordinates!.latLng!));
    add(DeliveryUpdateShippingOdrEvent(order));
  }

  void confirmNonSequentialDelivery(OrderModel order) {
    _currentOrder = order;
    add(
      const DeliveryDataChangeEvent(
        DeliveryDataChangeEvent.currentOrderChanged,
      ),
    );
    add(DeliveryConfirmNonSequentialEvent(order));
  }

  void cancelNonSequentialDelivery(OrderModel order) {
    _currentOrder = order;
    add(
      const DeliveryDataChangeEvent(
        DeliveryDataChangeEvent.currentOrderChanged,
      ),
    );
    add(DeliveryCancelNonSequentialEvent(order));
  }

  void navigateToFirstOrder() {
    var firstOrder = _orderShippings.firstWhereOrNull(
      (order) => order.status == OrderStatus.shipping.enumFromServer,
    );
    if (firstOrder != null) {
      _currentOrder = firstOrder;
      add(
        const DeliveryDataChangeEvent(
          DeliveryDataChangeEvent.currentOrderChanged,
        ),
      );
    }
  }

  void navigateToTransferedShipper(TransferedShipperInfo transferInfo) {
    add(DeliveryNavigateToTransferedShipperDesEvent(transferInfo));
  }

  void confirmTakeOver({required List<String> imgs}) {
    if (imgs.isEmpty) {
      error("empty_order_imgs_error");
    } else {
      add(DeliveryConfirmTakeOverEvent(imgs));
    }
  }

  void trackCalling([String? odrId]) {
    if (odrId != null) {
      add(DeliveryTrackCallingEvent(odrId));
    } else if (_packageId != null && _currentOrder?.orderId != null) {
      add(DeliveryTrackCallingEvent(_currentOrder!.orderId!));
    }
  }

  void openGoogleMap({required LatLng destinationCoor}) {
    _openGoogleMapUseCase.call(destinationCoor);
  }

  void dropPkg() {
    if (_packageId == null) return;
    add(DeliveryDropPkgEvent(_packageId!));
  }
}

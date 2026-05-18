import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/features/delivery_v2/data/enum.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/request/confirm_complete_delivery_request.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/request/get_routing_request.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/order_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/confirm_arrived_at_delivery_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/confirm_complete_delivery_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/confirm_take_over_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/fetch_existed_package_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/get_current_location_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/get_delivery_fail_reason_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/get_failed_orders_history_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/get_routing_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/start_delivery_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/track_delivery_calling_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/update_ord_shipping_status_use_case.dart';
import 'package:oneship_mobile/features/delivery_v2/presentation/bloc/delivery_event.dart';
import 'package:oneship_mobile/features/delivery_v2/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';
import 'package:oneship_mobile/di/injection_container.dart';

@lazySingleton
class DeliveryBloc extends Bloc<DeliveryEvent, DeliveryState> {
  final StartDeliveryUseCase _startDeliveryUseCase;
  final ConfirmArrivedAtDeliveryUseCase _confirmArrivedAtDeliveryUseCase;
  final ConfirmCompleteDeliveryUseCase _confirmCompleteDeliveryUseCase;
  final ConfirmTakeOverUseCase _confirmTakeOverUseCase;
  final FetchExistedPackageUseCase _fetchExistedPackageUseCase;
  final GetFailedOrdersHistoryUseCase _getFailedOrdersHistoryUseCase;
  final GetDeliveryFailReasonUseCase _getDeliveryFailReasonUseCase;
  final GetRoutingUseCase _getRoutingUseCase;
  final TrackDeliveryCallingUseCase _trackDeliveryCallingUseCase;
  final GetCurrentLocationUseCase _getCurrentLocationUseCase;
  final UpdateOrdShippingStatusUseCase _updateOrdShippingStatusUseCase;

  DeliveryBloc(
    this._startDeliveryUseCase,
    this._confirmArrivedAtDeliveryUseCase,
    this._confirmCompleteDeliveryUseCase,
    this._confirmTakeOverUseCase,
    this._fetchExistedPackageUseCase,
    this._getFailedOrdersHistoryUseCase,
    this._getDeliveryFailReasonUseCase,
    this._getRoutingUseCase,
    this._trackDeliveryCallingUseCase,
    this._getCurrentLocationUseCase,
    this._updateOrdShippingStatusUseCase,
  ) : super(const DeliveryState()) {
    on<DeliveryStarted>(_onDeliveryStarted);
    on<DeliveryArrivedAtDestination>(_onArrivedAtDestination);
    on<DeliveryOrderCompleted>(_onOrderCompleted);
    on<DeliveryContinued>(_onContinued);
    on<DeliveryReturnOrderRequested>(_onReturnOrderRequested);
    on<DeliveryTakeOverConfirmed>(_onTakeOverConfirmed);

    on<DeliveryRouteRequested>(_onRouteRequested);
    on<DeliveryCurrentOrderUpdated>(_onCurrentOrderUpdated);
    on<DeliveryOrderDetailViewed>(_onOrderDetailViewed);
    on<DeliveryNonSequentialConfirmed>(_onNonSequentialConfirmed);
    on<DeliveryNonSequentialCancelled>(_onNonSequentialCancelled);
    on<DeliveryTransferNavigated>(_onTransferNavigated);
    on<DeliveryFailReasonsRequested>(_onFailReasonsRequested);
    on<DeliveryFailedOrdersHistoryRequested>(_onFailedOrdersHistoryRequested);
    on<DeliveryHubMarkerAdded>(_onHubMarkerAdded);
    on<DeliveryCallTracked>(_onCallTracked);
    on<DeliveryActivePackageAccepted>(_onActivePackageAccepted);
    on<DeliveryReset>(_onReset);
  }


  Future<void> _onDeliveryStarted(
    DeliveryStarted event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      lastAction: DeliveryAction.startDelivery,
      errorMessage: null,
    ));

    final response = await _startDeliveryUseCase(event.packageId);

    if (response.state == Result.success) {
      await _refreshPackageState(emit);
      emit(state.copyWith(isProcessing: false, actionResult: response));
    } else {
      emit(state.copyWith(isProcessing: false, actionResult: response));
    }
  }

  Future<void> _onArrivedAtDestination(
    DeliveryArrivedAtDestination event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      lastAction: DeliveryAction.arrivedAtDestination,
      errorMessage: null,
    ));

    final location = await _getCurrentLocationUseCase.get();
    if (location == null) {
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: 'cannot_get_current_location',
      ));
      return;
    }

    final coordinates = CoordinatesEntity(
      latitude: location.latitude,
      longitude: location.longitude,
    );

    final response = await _confirmArrivedAtDeliveryUseCase(
      packageId: state.packageId!,
      orderId: state.currentOrder!.orderId,
      coordinates: coordinates,
    );

    if (response.state == Result.success) {
      emit(state.copyWith(
        isProcessing: false,
        actionResult: response,
        packageStatus: PackageStatus.arrivedDelivery,
      ));
    } else {
      emit(state.copyWith(isProcessing: false, actionResult: response));
    }
  }

  Future<void> _onOrderCompleted(
    DeliveryOrderCompleted event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      lastAction: DeliveryAction.orderCompleted,
      errorMessage: null,
    ));

    final location = await _getCurrentLocationUseCase.get();
    if (location == null) {
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: 'cannot_get_current_location',
      ));
      return;
    }

    final request = ConfirmCompleteDeliveryRequest(
      packageId: state.packageId,
      orderId: state.currentOrder!.orderId,
      status: OrderStatus.delivered.enumFromServer,
      latitude: location.latitude,
      longitude: location.longitude,
      files: [state.signaturePath, ...event.deliveryImages],
    );

    final response = await _confirmCompleteDeliveryUseCase(request);

    if (response.state == Result.success) {
      emit(state.copyWith(
        isProcessing: false,
        actionResult: response,
        packageStatus: PackageStatus.completedDelivery,
      ));
    } else {
      emit(state.copyWith(isProcessing: false, actionResult: response));
    }
  }

  void _onContinued(
    DeliveryContinued event,
    Emitter<DeliveryState> emit,
  ) {
    emit(state.copyWith(
      isContinuingDelivery: event.isContinue,
      navigationType: event.isContinue ? NavigationType.delivery : null,
      lastAction: DeliveryAction.continued,
    ));
  }

  Future<void> _onReturnOrderRequested(
    DeliveryReturnOrderRequested event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      lastAction: DeliveryAction.returnOrderRequested,
      errorMessage: null,
    ));
    emit(state.copyWith(isProcessing: false));
  }

  Future<void> _onTakeOverConfirmed(
    DeliveryTakeOverConfirmed event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      lastAction: DeliveryAction.takeOverConfirmed,
      errorMessage: null,
    ));

    final response = await _confirmTakeOverUseCase(
      transferId: state.transferedInfo!.transferId,
      imgs: event.imgs,
    );

    if (response.state == Result.success) {
      emit(state.copyWith(
        isProcessing: false,
        actionResult: response,
        transferedInfo: null,
      ));
    } else {
      emit(state.copyWith(isProcessing: false, actionResult: response));
    }
  }


  Future<void> _onRouteRequested(
    DeliveryRouteRequested event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      lastAction: DeliveryAction.routeRequested,
      errorMessage: null,
    ));

    final location = await _getCurrentLocationUseCase.get();
    if (location == null) {
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: 'cannot_get_current_location',
      ));
      return;
    }

    final request = GetRoutingRequest.fromCoordinates(
      origin: CoordinatesEntity(
        latitude: location.latitude,
        longitude: location.longitude,
      ),
      destination: event.destination,
    );

    final response = await _getRoutingUseCase(request);

    emit(state.copyWith(
      isProcessing: false,
      actionResult: response,
      navigationDestination: event.destination,
    ));
  }

  Future<void> _onCurrentOrderUpdated(
    DeliveryCurrentOrderUpdated event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      lastAction: DeliveryAction.currentOrderUpdated,
      errorMessage: null,
    ));

    final currentOrder = state.orders.firstWhereOrNull(
          (order) => order.orderStatus.isInDeliveryProcess,
        ) ??
        state.orders.firstOrNull;

    if (currentOrder == null) {
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: 'current_order_shipping_not_found',
      ));
      return;
    }

    final response = await _updateOrdShippingStatusUseCase(
      pkgId: state.packageId!,
      odrId: currentOrder.orderId,
      curOdrStatus: currentOrder.orderStatus,
    );

    if (response.state == Result.success) {
      emit(state.copyWith(
        isProcessing: false,
        actionResult: response,
        currentOrder: currentOrder,
        packageStatus: PackageStatus.delivering,
      ));
    } else {
      emit(state.copyWith(isProcessing: false, actionResult: response));
    }
  }

  void _onOrderDetailViewed(
    DeliveryOrderDetailViewed event,
    Emitter<DeliveryState> emit,
  ) {
    emit(state.copyWith(lastAction: DeliveryAction.orderDetailViewed));
  }

  void _onNonSequentialConfirmed(
    DeliveryNonSequentialConfirmed event,
    Emitter<DeliveryState> emit,
  ) {
    emit(state.copyWith(lastAction: DeliveryAction.nonSequentialConfirmed));
  }

  void _onNonSequentialCancelled(
    DeliveryNonSequentialCancelled event,
    Emitter<DeliveryState> emit,
  ) {
    emit(state.copyWith(lastAction: DeliveryAction.nonSequentialCancelled));
  }

  void _onTransferNavigated(
    DeliveryTransferNavigated event,
    Emitter<DeliveryState> emit,
  ) {
    final destination = event.transferedShipperInfo.coordinates;
    emit(state.copyWith(
      transferedInfo: event.transferedShipperInfo,
      navigationDestination: CoordinatesEntity(
        latitude: destination.latitude,
        longitude: destination.longitude,
      ),
      navigationType: NavigationType.takeOver,
      lastAction: DeliveryAction.transferNavigated,
    ));
  }

  Future<void> _onFailReasonsRequested(
    DeliveryFailReasonsRequested event,
    Emitter<DeliveryState> emit,
  ) async {
    final response = await _getDeliveryFailReasonUseCase();
    emit(state.copyWith(failReasons: response.data ?? []));
  }

  Future<void> _onFailedOrdersHistoryRequested(
    DeliveryFailedOrdersHistoryRequested event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(state.copyWith(
      isProcessing: true,
      lastAction: DeliveryAction.failedOrdersHistoryRequested,
    ));
    final userId = getIt<UserManager>().currentUser!.id!;
    final response = await _getFailedOrdersHistoryUseCase(userId);
    emit(state.copyWith(isProcessing: false, actionResult: response));
  }

  void _onHubMarkerAdded(
    DeliveryHubMarkerAdded event,
    Emitter<DeliveryState> emit,
  ) {
    emit(state.copyWith(
      hubCoordinates: event.coordinates,
      lastAction: DeliveryAction.hubMarkerAdded,
    ));
  }

  Future<void> _onCallTracked(
    DeliveryCallTracked event,
    Emitter<DeliveryState> emit,
  ) async {
    await _trackDeliveryCallingUseCase(
      pkgId: state.packageId!,
      ordId: event.orderId,
    );
  }

  void _onActivePackageAccepted(
    DeliveryActivePackageAccepted event,
    Emitter<DeliveryState> emit,
  ) {
    if (event.packageDataExists.data.isNotEmpty) {
      final pkg = event.packageDataExists.data.first;
      emit(state.copyWith(
        packageId: pkg.id,
        orders: pkg.orders,
        packageStatus: pkg.packageStatus,
        actionResult: Resource.success(event.packageDataExists),
        lastAction: DeliveryAction.activePackageAccepted,
      ));
    } else {
      emit(state.copyWith(
        actionResult: Resource.success(event.packageDataExists),
        lastAction: DeliveryAction.activePackageAccepted,
      ));
    }
  }

  void _onReset(
    DeliveryReset event,
    Emitter<DeliveryState> emit,
  ) {
    emit(const DeliveryState(lastAction: DeliveryAction.reset));
  }


  Future<void> _refreshPackageState(Emitter<DeliveryState> emit) async {
    final response = await _fetchExistedPackageUseCase();
    if (response.data != null) {
      final data = response.data!;
      if (data.data.isNotEmpty) {
        final pkg = data.data.first;
        emit(state.copyWith(
          packageId: pkg.id,
          orders: pkg.orders,
          packageStatus: pkg.packageStatus,
        ));
      }
    }
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/services/socket_service.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/remove_odrs_from_pkg_response.dart';
import 'package:oneship_mobile/features/order_management/data/repository/order_management_repository.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_event.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_state.dart';

@lazySingleton
class OrderScanningBloc extends Bloc<OrderScanningEvent, OrderScanningState> {
  OrderScanningBloc(this._repository)
    : super(OrderScanningGetListState(Resource.loading())) {
    on<OrderScanningGetListEvent>(_onFetchOrdersEvent);
    on<OrderScanningValidateExistedEvent>(_onValidateOrderExisted);
    on<OrderScanningConfirmFullQtyEvent>(_onConfirmFullQtyEvent);
    on<OrderScanningDataChangeEvent>(_onDataChangedEvent);
    on<OrderScanningErrorEvent>(_onError);
    on<OrderScanningSubmitRemovalOrdsEvent>(_onSubmitRemovalOdrsEvent);
    on<OrderScanningRemovalOdrsResponseEvent>(_onRemovalOdrsResponseEvent);
  }

  final OrderManagementRepository _repository;

  final SocketService _socketService = getIt<SocketService>();
  StreamSubscription? _socketSubscription;

  late String _packageId;

  List<OrderPackage> _orders = [];
  List<OrderPackage> get orders => _orders;
  int get checkedOrdPkgCount =>
      _orders.fold(0, (pre, value) => pre + (value.scanned == true ? 1 : 0));

  List<OrderPackage> _removalOrders = [];
  int get selectedPickUpOrdsQty => _orders.length - _removalOrders.length;

  bool get hasNoOdrScanned => _orders.every((odr) => odr.scanned == false);

  @override
  Future<void> close() {
    _socketSubscription?.cancel();
    return super.close();
  }

  FutureOr<void> _onFetchOrdersEvent(
    OrderScanningGetListEvent event,
    Emitter<OrderScanningState> emit,
  ) async {
    emit(OrderScanningGetListState(Resource.loading()));
    final response = await _repository.getOrderPackagesList(event.pkgId);
    _orders = response.data?.orders ?? [];
    emit(OrderScanningGetListState(response));
  }

  FutureOr<void> _onValidateOrderExisted(
    OrderScanningValidateExistedEvent event,
    Emitter<OrderScanningState> emit,
  ) async {
    emit(OrderScanningValidateExistedState(Resource.loading()));

    final response = await _repository.validateExistedOrder(
      packageId: _packageId,
      trackingCode: event.orderCode,
    );

    emit(
      OrderScanningValidateExistedState(
        response,
        orderCode: event.orderCode,
        // order: foundOrder,
      ),
    );

    if (response.state == Result.success) {
      _onScannedPackage(event.orderCode);
    }
  }

  FutureOr<void> _onConfirmFullQtyEvent(
    OrderScanningConfirmFullQtyEvent event,
    Emitter<OrderScanningState> emit,
  ) async {
    emit(OrderScanningConfirmFullQtyState(Resource.loading()));
    final response = await _repository.confirmOrderQuantity(_packageId);
    emit(OrderScanningConfirmFullQtyState(response));
  }

  FutureOr<void> _onDataChangedEvent(
    OrderScanningDataChangeEvent event,
    Emitter<OrderScanningState> emit,
  ) {
    emit(OrderScanningDataChangedState(event.orders));
  }

  FutureOr<void> _onError(
    OrderScanningErrorEvent event,
    Emitter<OrderScanningState> emit,
  ) {
    emit(OrderScanningErrorState(event.message));
  }

  FutureOr<void> _onSubmitRemovalOdrsEvent(
    OrderScanningSubmitRemovalOrdsEvent event,
    Emitter<OrderScanningState> emit,
  ) async {
    emit(OrderScanningSubmitedRemovalOrdsState(Resource.loading()));
    final response = await _repository.removeOrdsFromPkg(
      _packageId,
      ordIds: event.odrIds,
    );

    if (response.state == Result.error) {
      emit(
        OrderScanningSubmitedRemovalOrdsState(
          Resource.error(response.message, response.statusCode),
        ),
      );
    }
  }

  FutureOr<void> _onRemovalOdrsResponseEvent(
    OrderScanningRemovalOdrsResponseEvent event,
    Emitter<OrderScanningState> emit,
  ) {
    emit(
      OrderScanningSubmitedRemovalOrdsState(Resource.success(event.isApproved)),
    );
  }

  void _onScannedPackage(String trackingCode) {
    _orders =
        _orders.map((package) {
          if (package.trackingCode == trackingCode) {
            return package.copyWith(scanned: true, isPickable: true);
          }
          return package;
        }).toList();
    add(OrderScanningDataChangeEvent(_orders));
  }

  @PostConstruct()
  void listenSocketStream() {
    _socketSubscription?.cancel();
    _socketSubscription = _socketService.stream.listen((message) {
      switch (message.event) {
        case SocketEvent.pkgRemoveRequestResponse:
          AppLogger().log("remove odrs response socket", detail: message.data);
          final response = RemoveOdrsFromPkgResponse.fromJson(message.data);
          add(
            OrderScanningRemovalOdrsResponseEvent(
              isApproved: response.isApproved ?? false,
            ),
          );
          break;
      }
    });
  }

  void error(String message) {
    add(OrderScanningErrorEvent(message));
  }

  void fetchOrderPackages(String pkgId) {
    _packageId = pkgId;
    add(OrderScanningGetListEvent(pkgId));
  }

  void confirmOrderQuantity() {
    add(const OrderScanningConfirmFullQtyEvent());
  }

  bool validateExistedOrder(String scannedCode, {bool isManualInput = false}) {
    if (isManualInput && scannedCode.length < Constant.minOrderCodeCharacters) {
      error(
        "manual_input_hint".tr(args: ["${Constant.minOrderCodeCharacters}"]),
      );
      return false;
    }

    var foundItem = _orders.firstWhereOrNull((e) {
      if (isManualInput) {
        return e.trackingCode?.endsWith(scannedCode) ?? false;
      }
      return e.trackingCode == scannedCode;
    });

    if (foundItem == null) {
      error("not_match_scanned_tracking_code");
      return false;
    } else {
      if (foundItem.scanned == true) return true;
      add(OrderScanningValidateExistedEvent(foundItem.trackingCode!));
      return true;
    }
  }

  void setPickableOrder(String orderId, {required bool isPickable}) {
    final newPackages = List<OrderPackage>.from(_orders);
    final index = newPackages.indexWhere((o) => o.orderId == orderId);

    if (index == -1) return;

    final isFirst = index == 0;
    final isLast = index == newPackages.length - 1;

    // ❌ Case remove (isPickable = false)
    if (!isPickable) {
      if (!isLast && newPackages[index + 1].isPickable) {
        error("cannot_remove_order".tr());
        return;
      }
    }

    // ❌ Case add (isPickable = true)
    if (isPickable) {
      if (!isFirst && !newPackages[index - 1].isPickable) {
        error("cannot_add_order".tr());
        return;
      }
    }

    newPackages[index] = newPackages[index].copyWith(isPickable: isPickable);

    _orders = newPackages;
    add(OrderScanningDataChangeEvent(_orders));
  }

  void submitRemovalOrds() {
    final odrIds = _removalOrders.map((odr) => odr.orderId ?? "").toList();
    add(OrderScanningSubmitRemovalOrdsEvent(odrIds));
  }

  bool validateQty() {
    var _removalOrd =
        _orders
            .where((odr) => odr.scanned != true || odr.isPickable != true)
            .toList();
    _removalOrders = _removalOrd;
    return _removalOrd.isEmpty;
  }

  void reset() {
    _packageId = "";
    _orders = [];
    _removalOrders = [];
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';
import 'package:oneship_mobile/features/order_management/data/models/delivery_history_filter_request.dart';
import 'package:oneship_mobile/features/order_management/data/models/request/return_orders_request.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_delivery_history_response.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_nearby_hubs_response.dart';
import 'package:oneship_mobile/features/order_management/data/repository/order_management_repository.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_event.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class OrderManagementBloc
    extends Bloc<OrderManagementEvent, OrderManagementState> {
  OrderManagementBloc(this._repository)
    : super(OrderManagementFetchedState(Resource.loading())) {
    on<OrderManagementFetchingEvent>(_onFetchDeliveryHistoryEvent);
    on<OrderManagementLoadMoreEvent>(_onLoadMoreDeliveryHistoryEvent);
    on<OrderManagementFilterChangeEvent>(_onFilterChanged);
    on<OrderManagementDataChangeEvent>(_onDataChanged);
    on<OrderManagementGetNearbyHubsEvent>(_onGetNearbyHubs);
    on<OrderManagementReturnOrdersEvent>(_onReturnOrders);
  }

  final OrderManagementRepository _repository;
  final DateFormat _requestDateFormat = DateFormat(Constant.requestDateFormat);

  Resource<GetDeliveryHistoryResponse> _getHistoryRes = Resource.loading();
  int get _currentPage => _getHistoryRes.data?.meta?.page ?? 1;
  bool get hasMoreData => _getHistoryRes.data?.meta?.hasNext ?? false;
  List<DeliveryHistoryRecord> _deliveryHistory = const [];
  List<DeliveryHistoryRecord> get deliveryHistory => _deliveryHistory;

  DeliveryHistoryFilterRequest? _filter;
  DeliveryHistoryFilterRequest? get filter => _filter;
  set filter(DeliveryHistoryFilterRequest? value) {
    _filter = value;
  }

  List<NearbyHub> _nearbyHubs = [];
  List<NearbyHub> get nearbyHub => _nearbyHubs;
  NearbyHub? _selectedHub;
  NearbyHub? get selectedHub => _selectedHub;
  set selectedHub(NearbyHub? value) {
    _selectedHub = _selectedHub?.shopId == value?.shopId ? null : value;
    add(
      OrderManagementDataChangeEvent(
        OrderManagementDataChangeEvent.selectedHubChanged,
        value,
      ),
    );
  }

  LatLng? get selectedHubCoor => LatLng(
    _selectedHub?.coordinates?.coordinates.lastOrNull ?? 0,
    _selectedHub?.coordinates?.coordinates.firstOrNull ?? 0,
  );

  List<OrderModel> _returnedOrders = [];
  List<OrderModel> get returnedOrders => _returnedOrders;
  set returnedOrders(List<OrderModel> value) {
    _returnedOrders = value;
    add(
      OrderManagementDataChangeEvent(
        OrderManagementDataChangeEvent.returnedOrdersChanged,
        value,
      ),
    );
  }

  FutureOr<void> _onFetchDeliveryHistoryEvent(
    OrderManagementFetchingEvent event,
    Emitter<OrderManagementState> emit,
  ) async {
    emit(OrderManagementFetchedState(Resource.loading()));
    final response = await _repository.getDeliveryHistory(
      deliveryFrom:
          _filter?.deliveryFrom != null
              ? _requestDateFormat.format(_filter!.deliveryFrom!)
              : null,
      deliveryTo:
          _filter?.deliveryTo != null
              ? _requestDateFormat.format(_filter!.deliveryTo!)
              : null,
      status: _filter?.status?.enumFromServer,
    );
    _getHistoryRes = response;
    _deliveryHistory = response.data?.data ?? [];
    emit(OrderManagementFetchedState(response));
  }

  FutureOr<void> _onLoadMoreDeliveryHistoryEvent(
    OrderManagementLoadMoreEvent event,
    Emitter<OrderManagementState> emit,
  ) async {
    final response = await _repository.getDeliveryHistory(
      page: _currentPage + 1,
    );
    _getHistoryRes = response;
    _deliveryHistory = [..._deliveryHistory, ...response.data?.data ?? []];
    emit(OrderManagementFetchedState(response));
  }

  FutureOr<void> _onFilterChanged(
    OrderManagementFilterChangeEvent event,
    Emitter<OrderManagementState> emit,
  ) {
    emit(const OrderManagementFilterChangedState());
  }

  FutureOr<void> _onDataChanged(
    OrderManagementDataChangeEvent event,
    Emitter<OrderManagementState> emit,
  ) {
    emit(OrderManagementDataChangedState(event.event, event.data));
  }

  FutureOr<void> _onGetNearbyHubs(
    OrderManagementGetNearbyHubsEvent event,
    Emitter<OrderManagementState> emit,
  ) async {
    emit(OrderManagementGetNearbyHubsState(Resource.loading()));
    final response = await _repository.getNearbyHubs(
      latitude: event.currentLocation.latitude,
      longitude: event.currentLocation.longitude,
    );
    _nearbyHubs = response.data?.data ?? [];

    // test
    // _nearbyHubs = [
    //   NearbyHub.fromJson({
    //     "shopId": "01934567-89ab-7def-0123-456789abcdef",
    //     "shopName": "Hub Central District 1",
    //     "address": "123 Le Loi, District 1, Ho Chi Minh City",
    //     "phone": "+84901234567",
    //     "coordinates": {
    //       "type": "Point",
    //       "coordinates": [106.660172, 10.762622],
    //     },
    //     "distance": 1250.5,
    //   }),
    // ];

    emit(OrderManagementGetNearbyHubsState(response));
  }

  FutureOr<void> _onReturnOrders(
    OrderManagementReturnOrdersEvent event,
    Emitter<OrderManagementState> emit,
  ) async {
    emit(OrderManagementReturnedOrdersState(Resource.loading()));
    final response = await _repository.returnOrdersToHub(
      hubId: event.hubId,
      requestBody: event.request,
    );
    emit(OrderManagementReturnedOrdersState(response));
  }

  void fetchDeliveryHistory() {
    add(const OrderManagementFetchingEvent());
  }

  void loadMoreDeliveryHistory() {
    if (!hasMoreData) return;
    add(const OrderManagementLoadMoreEvent());
  }

  void filtDeliveryHistory(DeliveryHistoryFilterRequest? selectedFilter) {
    filter = selectedFilter;
    add(const OrderManagementFetchingEvent());
  }

  void fetchNearbyHubs(LatLng currentLocation) {
    add(OrderManagementGetNearbyHubsEvent(currentLocation));
  }

  void returnOrdersToHub(LatLng currentLocation) {
    LatLng _currentLoc =
        kDebugMode ? _selectedHub!.coordinates!.latLng! : currentLocation;
    ReturnOrdersRequest request = ReturnOrdersRequest(
      orderIds: _returnedOrders.map((e) => e.orderId ?? "").toList(),

      latitude: _currentLoc.latitude,
      longitude: _currentLoc.longitude,
    );
    add(
      OrderManagementReturnOrdersEvent(
        hubId: _selectedHub?.shopId ?? "",
        request: request,
      ),
    );
  }
}

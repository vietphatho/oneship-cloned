import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';
import 'package:oneship_mobile/features/order_management/data/models/request/return_orders_request.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class OrderManagementEvent {
  const OrderManagementEvent();
}

class OrderManagementFetchingEvent extends OrderManagementEvent {
  const OrderManagementFetchingEvent();
}

class OrderManagementLoadMoreEvent extends OrderManagementEvent {
  const OrderManagementLoadMoreEvent();
}

class OrderManagementFilterChangeEvent extends OrderManagementEvent {
  final DateTime? deliveryFrom;
  final DateTime? deliveryTo;
  final OrderStatus? status;

  const OrderManagementFilterChangeEvent({
    this.deliveryFrom,
    this.deliveryTo,
    this.status,
  });
}

class OrderManagementDataChangeEvent extends OrderManagementEvent {
  final String event;
  final dynamic data;

  OrderManagementDataChangeEvent(this.event, [this.data]);

  static const String selectedHubChanged = "selected_hub_changed";
  static const String returnedOrdersChanged = "returned_orders_changed";
}

class OrderManagementGetNearbyHubsEvent extends OrderManagementEvent {
  final LatLng currentLocation;

  const OrderManagementGetNearbyHubsEvent(this.currentLocation);
}

class OrderManagementReturnOrdersEvent extends OrderManagementEvent {
  final String hubId;
  final ReturnOrdersRequest request;

  const OrderManagementReturnOrdersEvent({
    required this.hubId,
    required this.request,
  });
}

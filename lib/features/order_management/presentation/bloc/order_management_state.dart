import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_delivery_history_response.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_nearby_hubs_response.dart';

abstract class OrderManagementState {
  const OrderManagementState();
}

class OrderManagementFetchedState extends OrderManagementState {
  const OrderManagementFetchedState(this.resource);

  final Resource<GetDeliveryHistoryResponse> resource;
}

class OrderManagementFilterChangedState extends OrderManagementState {
  const OrderManagementFilterChangedState();
}

class OrderManagementDataChangedState extends OrderManagementState {
  final String event;
  final dynamic data;

  OrderManagementDataChangedState(this.event, [this.data]);
}

class OrderManagementGetNearbyHubsState extends OrderManagementState {
  final Resource<GetNearbyHubsResponse> resource;

  OrderManagementGetNearbyHubsState(this.resource);
}

class OrderManagementReturnedOrdersState extends OrderManagementState {
  final Resource resource;

  OrderManagementReturnedOrdersState(this.resource);
}

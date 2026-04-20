import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';

abstract class OrderScanningState {
  const OrderScanningState();
}

class OrderScanningGetListState extends OrderScanningState {
  final Resource<GetPackagesListResponse> resource;

  const OrderScanningGetListState(this.resource);
}

class OrderScanningValidateExistedState extends OrderScanningState {
  final Resource resource;
  final String? orderCode;
  final OrderModel? order;

  OrderScanningValidateExistedState(
    this.resource, {
    this.orderCode,
    this.order,
  });
}

class OrderScanningConfirmFullQtyState extends OrderScanningState {
  final Resource resource;

  const OrderScanningConfirmFullQtyState(this.resource);
}

class OrderScanningDataChangedState extends OrderScanningState {
  final List<OrderPackage> orders;

  const OrderScanningDataChangedState(this.orders);
}

class OrderScanningErrorState extends OrderScanningState {
  final String message;

  const OrderScanningErrorState(this.message);
}

class OrderScanningSubmitedRemovalOrdsState extends OrderScanningState {
  final Resource<bool> resource;

  const OrderScanningSubmitedRemovalOrdsState(this.resource);
}

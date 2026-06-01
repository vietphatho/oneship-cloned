import 'package:oneship_mobile/core/base/models/base_coordinates.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/package.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/route_path.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class DeliveryState {
  const DeliveryState();
}

class DeliveryInitState extends DeliveryState {
  const DeliveryInitState();
}

class DeliveryDataChangedState extends DeliveryState {
  final String event;
  final dynamic data;

  DeliveryDataChangedState(this.event, [this.data]);
}

class DeliveryErrorState extends DeliveryState {
  final String message;

  DeliveryErrorState(this.message);
}

/// Xác nhận nhận hàng
class DeliveryConfirmReceiveOrdersState extends DeliveryState {
  final Resource resource;

  const DeliveryConfirmReceiveOrdersState(this.resource);
}

/// Bắt đầu giao hàng
class StartDeliveryState extends DeliveryState {
  final Resource resource;

  StartDeliveryState(this.resource);
}

class StartIncompletedDeliveryState extends DeliveryState {
  final Resource resource;
  final Package? newPkg;

  StartIncompletedDeliveryState(this.resource, {this.newPkg});
}

/// Xác nhận đến nơi giao hàng/shop
class ConfirmArrivedState extends DeliveryState {
  final Resource resource;

  ConfirmArrivedState(this.resource);
}

/// Hoàn thành giao hàng thành công 1 đơn
class ConfirmCompleteDeliveryState extends DeliveryState {
  final Resource<LatLng> resource;
  final String? ordId;

  ConfirmCompleteDeliveryState(this.resource, {this.ordId});
}

class DeliveryResetState extends DeliveryState {
  const DeliveryResetState();
}

/// Tiếp tục giao đơn kế tiếp trong túi hàng
class ContinueDeliveryState extends DeliveryState {
  final bool isContinue;

  ContinueDeliveryState(this.isContinue);
}

/// Xác nhận tiếp tục giao túi chưa hoàn tất
class DeliveryContinueIncompletedPackageState extends DeliveryState {
  final ExistedPackageResponse pkg;

  const DeliveryContinueIncompletedPackageState(this.pkg);
}

/// Hiển thị thông tin của túi hàng thứ 2 đã được phân công
class ViewDetailsCombineOrderState extends DeliveryState {
  const ViewDetailsCombineOrderState();
}

/// Huỷ đơn/tạm hoãn
class ReturnOrderState extends DeliveryState {
  final Resource<LatLng> resource;
  final String? ordId;

  ReturnOrderState(this.resource, {this.ordId});
}

class GetFailedOrdersHistoryState extends DeliveryState {
  const GetFailedOrdersHistoryState();
}

/// Chuyển trạng thái đơn sắp giao kế tiếp => đang giao
class DeliveryUpdatedCurShippingOdrState extends DeliveryState {
  // The destination coordinates
  final LatLng destination;
  final Resource resource;

  const DeliveryUpdatedCurShippingOdrState(
    this.resource, {
    required this.destination,
  });
}

/// Thêm marker hub vào bản đồ
class DeliveryHubMarkerAddedState extends DeliveryState {
  final LatLng coordinates;

  DeliveryHubMarkerAddedState(this.coordinates);
}

/// Lấy hàng thành công
class PickupPackageState extends DeliveryState {
  final Resource resource;
  const PickupPackageState(this.resource);
}

class PickupIncompletedPackageState extends DeliveryState {
  final Resource resource;
  const PickupIncompletedPackageState(this.resource);
}

/// Hiện marker ở shop
class DeliveryArrivedShopState extends DeliveryState {
  final BaseCoordinates? shopLocation;
  const DeliveryArrivedShopState(this.shopLocation);
}

class DeliveryArrivedShopIncompletedPkgState extends DeliveryState {
  final BaseCoordinates? shopLocation;

  const DeliveryArrivedShopIncompletedPkgState(this.shopLocation);
}

class GetRoutingState extends DeliveryState {
  final Resource<RoutePath> resource;
  final LatLng? destination;

  GetRoutingState(this.resource, {this.destination});
}

class AcceptCombinePackageState extends DeliveryState {
  const AcceptCombinePackageState();
}

/// Sự kiện chọn xem thông tin đơn hàng, hiện các tuỳ chọn với đơn hàng.
class DeliveryViewOrderDetailState extends DeliveryState {
  final OrderModel order;

  const DeliveryViewOrderDetailState(this.order);
}

class DeliveryConfirmedNonSequentialState extends DeliveryState {
  final Resource resource;

  const DeliveryConfirmedNonSequentialState(this.resource);
}

class DeliveryCanceledNonSequentialState extends DeliveryState {
  const DeliveryCanceledNonSequentialState();
}

class DeliveryNavigateToTransferedShipperDesState extends DeliveryState {
  final Resource<LatLng> resource;

  DeliveryNavigateToTransferedShipperDesState(this.resource);
}

class DeliveryConfirmTakeOverState extends DeliveryState {
  final Resource resource;

  DeliveryConfirmTakeOverState(this.resource);
}

class DeliveryTrackCallingState extends DeliveryState {
  const DeliveryTrackCallingState();
}

class DeliveryDropPkgState extends DeliveryState {
  final Resource resource;

  const DeliveryDropPkgState(this.resource);
}

import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/package.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/transfered_shipper_info_response.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class DeliveryEvent {
  const DeliveryEvent();
}

class DeliveryResetEvent extends DeliveryEvent {
  const DeliveryResetEvent();
}

class DeliveryErrorEvent extends DeliveryEvent {
  final String message;

  const DeliveryErrorEvent(this.message);
}

class DeliveryDataChangeEvent extends DeliveryEvent {
  final String event;
  final dynamic data;

  const DeliveryDataChangeEvent(this.event, [this.data]);

  static const String scannedPackagesChanged = "scanned_packages_changed";
  static const String hubAddressChanged = "hub_address_changed";
  static const String hubSymbolChanged = "hub_symbol_changed";
  static const String shopSymbolChanged = "shop_symbol_changed";
  static const String currentOrderChanged = "current_order_changed";
  static const String navigationTypeChanged = "navigation_type_changed";
}

class DeliveryConfirmReceiveOrdersEvent extends DeliveryEvent {
  final List<String> pickUpOrderImages;

  const DeliveryConfirmReceiveOrdersEvent(this.pickUpOrderImages);
}

class StartDeliveryEvent extends DeliveryEvent {
  final String packageId;
  const StartDeliveryEvent(this.packageId);
}

class StartIncompletedDeliveryEvent extends DeliveryEvent {
  final Package pkg;
  final Package? newPkg;

  const StartIncompletedDeliveryEvent(this.pkg, {this.newPkg});
}

class DeliveryContinueIncompletedMergedPkgEvent extends DeliveryEvent {
  final Package mergedPkg;

  const DeliveryContinueIncompletedMergedPkgEvent(this.mergedPkg);
}

class ConfirmArrivedAtShopEvent extends DeliveryEvent {
  const ConfirmArrivedAtShopEvent();
}

class ConfirmArrivedAtDeliveryEvent extends DeliveryEvent {
  const ConfirmArrivedAtDeliveryEvent();
}

class ConfirmCompleteDeliveryEvent extends DeliveryEvent {
  final List<String> pickUpOrderImages;
  const ConfirmCompleteDeliveryEvent(this.pickUpOrderImages);
}

class ContinueDeliveryEvent extends DeliveryEvent {
  final bool isContinue;
  const ContinueDeliveryEvent(this.isContinue);
}

class AcceptActivePackageEvent extends DeliveryEvent {
  final ExistedPackageResponse packageDataExists;
  const AcceptActivePackageEvent(this.packageDataExists);
}

class ViewDetailsCombineOrderEvent extends DeliveryEvent {
  const ViewDetailsCombineOrderEvent();
}

class ReturnOrderEvent extends DeliveryEvent {
  final String reasonId;
  final OrderStatus reasonType;
  final List<String> pickUpOrderImages;
  const ReturnOrderEvent(
    this.reasonId,
    this.pickUpOrderImages,
    this.reasonType,
  );
}

class GetFailedOrdersHistory extends DeliveryEvent {
  const GetFailedOrdersHistory();
}

class DeliveryUpdateCurrentShippingOdrEvent extends DeliveryEvent {
  const DeliveryUpdateCurrentShippingOdrEvent();
}

class DeliveryUpdateShippingOdrEvent extends DeliveryEvent {
  final OrderModel order;

  const DeliveryUpdateShippingOdrEvent(this.order);
}

class DeliveryAddHubMarkerEvent extends DeliveryEvent {
  final LatLng coordinates;

  const DeliveryAddHubMarkerEvent(this.coordinates);
}

class GetDeliveryFailReasonEvent extends DeliveryEvent {
  const GetDeliveryFailReasonEvent();
}

class PickupPackageEvent extends DeliveryEvent {
  final String packageId;
  const PickupPackageEvent(this.packageId);
}

class PickupIncomingPackageEvent extends DeliveryEvent {
  final Package pkg;

  const PickupIncomingPackageEvent(this.pkg);
}

class DeliveryArrivedShopExistedPkgEvent extends DeliveryEvent {
  final Package pkg;

  DeliveryArrivedShopExistedPkgEvent(this.pkg);
}

class GetRoutingEvent extends DeliveryEvent {
  final LatLng destination;

  const GetRoutingEvent(this.destination);
}

class AcceptCombinePackageEvent extends DeliveryEvent {
  const AcceptCombinePackageEvent();
}

class DeliveryViewOrderDetailEvent extends DeliveryEvent {
  final OrderModel order;

  DeliveryViewOrderDetailEvent(this.order);
}

class DeliveryConfirmNonSequentialEvent extends DeliveryEvent {
  final OrderModel order;

  DeliveryConfirmNonSequentialEvent(this.order);
}

class DeliveryCancelNonSequentialEvent extends DeliveryEvent {
  final OrderModel order;

  DeliveryCancelNonSequentialEvent(this.order);
}

class DeliveryNavigateToTransferedShipperDesEvent extends DeliveryEvent {
  final TransferedShipperInfo transferedShipperInfo;

  DeliveryNavigateToTransferedShipperDesEvent(this.transferedShipperInfo);
}

class DeliveryConfirmTakeOverEvent extends DeliveryEvent {
  final List<String> imgs;

  const DeliveryConfirmTakeOverEvent(this.imgs);
}

class DeliveryTrackCallingEvent extends DeliveryEvent {
  final String odrId;

  const DeliveryTrackCallingEvent(this.odrId);
}

class DeliveryDropPkgEvent extends DeliveryEvent {
  final String pkgId;

  DeliveryDropPkgEvent(this.pkgId);
}

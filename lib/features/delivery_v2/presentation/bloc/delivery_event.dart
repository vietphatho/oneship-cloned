import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/existed_package_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/scanning_ord_info_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/transfered_shipper_info_entity.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

abstract class DeliveryEvent {
  const DeliveryEvent();
}


class DeliveryStarted extends DeliveryEvent {
  final String packageId;
  const DeliveryStarted(this.packageId);
}

class DeliveryArrivedAtDestination extends DeliveryEvent {
  const DeliveryArrivedAtDestination();
}

class DeliveryOrderCompleted extends DeliveryEvent {
  final List<String> deliveryImages;
  const DeliveryOrderCompleted(this.deliveryImages);
}

class DeliveryContinued extends DeliveryEvent {
  final bool isContinue;
  const DeliveryContinued(this.isContinue);
}

class DeliveryReturnOrderRequested extends DeliveryEvent {
  final String reasonId;
  final OrderStatus reasonType;
  final List<String> images;
  const DeliveryReturnOrderRequested({
    required this.reasonId,
    required this.reasonType,
    required this.images,
  });
}

class DeliveryTakeOverConfirmed extends DeliveryEvent {
  final List<String> imgs;
  const DeliveryTakeOverConfirmed(this.imgs);
}


class DeliveryRouteRequested extends DeliveryEvent {
  final CoordinatesEntity destination;
  const DeliveryRouteRequested(this.destination);
}

class DeliveryCurrentOrderUpdated extends DeliveryEvent {
  const DeliveryCurrentOrderUpdated();
}

class DeliveryOrderDetailViewed extends DeliveryEvent {
  final ScanningOrdInfoEntity order;
  const DeliveryOrderDetailViewed(this.order);
}

class DeliveryNonSequentialConfirmed extends DeliveryEvent {
  const DeliveryNonSequentialConfirmed();
}

class DeliveryNonSequentialCancelled extends DeliveryEvent {
  const DeliveryNonSequentialCancelled();
}

class DeliveryTransferNavigated extends DeliveryEvent {
  final TransferedShipperInfoEntity transferedShipperInfo;
  const DeliveryTransferNavigated(this.transferedShipperInfo);
}

class DeliveryFailReasonsRequested extends DeliveryEvent {
  const DeliveryFailReasonsRequested();
}

class DeliveryFailedOrdersHistoryRequested extends DeliveryEvent {
  const DeliveryFailedOrdersHistoryRequested();
}

class DeliveryHubMarkerAdded extends DeliveryEvent {
  final CoordinatesEntity coordinates;
  const DeliveryHubMarkerAdded(this.coordinates);
}

class DeliveryCallTracked extends DeliveryEvent {
  final String orderId;
  const DeliveryCallTracked(this.orderId);
}

class DeliveryActivePackageAccepted extends DeliveryEvent {
  final ExistedPackageEntity packageDataExists;
  const DeliveryActivePackageAccepted(this.packageDataExists);
}

class DeliveryReset extends DeliveryEvent {
  const DeliveryReset();
}

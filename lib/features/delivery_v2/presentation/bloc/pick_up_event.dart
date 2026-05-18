import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';

abstract class PickUpEvent {
  const PickUpEvent();
}

class PickUpStarted extends PickUpEvent {
  final String packageId;
  final CoordinatesEntity shopCoordinates;

  const PickUpStarted({
    required this.packageId,
    required this.shopCoordinates,
  });
}

class PickUpArrivedAtShop extends PickUpEvent {
  const PickUpArrivedAtShop();
}

class PickUpOrderScanned extends PickUpEvent {
  final String trackingCode;

  const PickUpOrderScanned({
    required this.trackingCode,
  });
}

class PickUpAllOrdersConfirmed extends PickUpEvent {
  const PickUpAllOrdersConfirmed();
}

class PickUpCompleted extends PickUpEvent {
  final List<String> pickUpImages;

  const PickUpCompleted({
    required this.pickUpImages,
  });
}

class PickUpLocationUpdated extends PickUpEvent {
  final CoordinatesEntity location;

  const PickUpLocationUpdated({
    required this.location,
  });
}

class PickUpRouteRequested extends PickUpEvent {
  final CoordinatesEntity destination;

  const PickUpRouteRequested({
    required this.destination,
  });
}

class PickUpReset extends PickUpEvent {
  const PickUpReset();
}

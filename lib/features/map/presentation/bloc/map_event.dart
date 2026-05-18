import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class MapEvent {
  const MapEvent();
}

class FocusDestinationEvent extends MapEvent {
  const FocusDestinationEvent({required this.location, this.bearing = 0});

  final LatLng location;
  final double bearing;
}

class UpdateTrackingCameraPositionEvent extends MapEvent {
  final bool isEnable;

  UpdateTrackingCameraPositionEvent({required this.isEnable});
}

class UpdateCurrentRouteEvent extends MapEvent {
  final List<LatLng>? currentRoute;

  UpdateCurrentRouteEvent({required this.currentRoute});
}

class UpdateCurrentLocationEvent extends MapEvent {
  final LatLng? currentLocation;

  UpdateCurrentLocationEvent({required this.currentLocation});
}

class UpdateCurrentHeadingEvent extends MapEvent {
  final double currentHeading;

  UpdateCurrentHeadingEvent({required this.currentHeading});
}

class StartCompassListenerEvent extends MapEvent {
  StartCompassListenerEvent();
}

class StopCompassListenerEvent extends MapEvent {
  StopCompassListenerEvent();
}

class FitCameraToRouteEvent extends MapEvent {
  const FitCameraToRouteEvent({required this.routePoints,});

  final List<LatLng> routePoints;
}

class SetMapCtrlEvent extends MapEvent {
  final VietmapController mapCtrl;

  SetMapCtrlEvent(this.mapCtrl);
}

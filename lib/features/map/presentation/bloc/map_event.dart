import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class MapEvent {
  const MapEvent();
}

class LoadMapStyleEvent extends MapEvent {
  final bool isDarkStyle;

  const LoadMapStyleEvent({this.isDarkStyle = false});
}

class SetMapCtrlEvent extends MapEvent {
  final VietmapController mapCtrl;

  SetMapCtrlEvent(this.mapCtrl);
}

class FocusToDestinationEvent extends MapEvent {
  const FocusToDestinationEvent({required this.destination, this.bearing = 0});

  final LatLng destination;
  final double bearing;
}

class UpdateTrackingCameraPositionEvent extends MapEvent {
  final bool isEnable;

  UpdateTrackingCameraPositionEvent({required this.isEnable});
}

class UpdateFollowingPointerEvent extends MapEvent {
  final bool isEnable;

  UpdateFollowingPointerEvent({required this.isEnable});
}

class UpdateCurrentHeadingEvent extends MapEvent {
  final double heading;

  UpdateCurrentHeadingEvent(this.heading);
}

class UpdateCurrentLocationEvent extends MapEvent {
  final LatLng coordinates;

  UpdateCurrentLocationEvent(this.coordinates);
}

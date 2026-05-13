import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class MapEvent {
  const MapEvent();
}

class FocusToMyLocation extends MapEvent {
  const FocusToMyLocation({required this.myLocation, this.bearing = 0});

  final LatLng myLocation;
  final double bearing;
}

class UpdateTrackingCameraPositionEvent extends MapEvent {
  final bool isEnable;

  UpdateTrackingCameraPositionEvent({required this.isEnable});
}

class SetMapCtrlEvent extends MapEvent {
  final VietmapController mapCtrl;

  SetMapCtrlEvent(this.mapCtrl);
}

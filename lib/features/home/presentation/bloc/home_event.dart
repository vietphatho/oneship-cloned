import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class HomeEvent {
  const HomeEvent();
}

class ChangeOperatingStatus extends HomeEvent {
  final bool isConnection;

  ChangeOperatingStatus(this.isConnection);
}

class UpdateCoordinatesEvent extends HomeEvent {
  const UpdateCoordinatesEvent(this.coordinates);

  final LatLng coordinates;
}

class NavigateIndexBottomEvent extends HomeEvent {
  final int indexBottom;
  const NavigateIndexBottomEvent(this.indexBottom);
}

// class UpdateUserHeading extends HomeEvent {
//   final double heading;

//   UpdateUserHeading(this.heading);
// }

// class UpdateUserLocationEvent extends HomeEvent {
//   final LatLng curPos;

//   UpdateUserLocationEvent(this.curPos);
// }

class HomeExportLogsEvent extends HomeEvent {
  const HomeExportLogsEvent(this.date);

  final DateTime date;
}

class HomeUpdateAvailabilityStatusEvent extends HomeEvent {
  final bool status;
  final LatLng coordinates;

  HomeUpdateAvailabilityStatusEvent({
    required this.status,
    required this.coordinates,
  });
}

class HomeCheckingUserProfileEvent extends HomeEvent {
  const HomeCheckingUserProfileEvent();
}

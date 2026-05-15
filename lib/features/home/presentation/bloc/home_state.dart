import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeConnectionState extends HomeState {
  final Resource<bool> resource;

  HomeConnectionState(this.resource);
}

class UpdateCoordinatesState extends HomeState {
  final Resource<bool> resource;

  UpdateCoordinatesState(this.resource);
}

class IndexBottomState extends HomeState {
  final int indexBottom;

  IndexBottomState(this.indexBottom);
}

// class UserHeadingState extends HomeState {
//   final double heading;

//   UserHeadingState(this.heading);
// }

// class UserLocationState extends HomeState {
//   final LatLng curPos;

//   UserLocationState(this.curPos);
// }

class HomeExportedLogsState extends HomeState {
  final Resource data;

  HomeExportedLogsState(this.data);
}

class HomeUpdatedAvailabilityStatusState extends HomeState {
  final Resource resource;

  HomeUpdatedAvailabilityStatusState(this.resource);
}

class HomeCheckedUserProfileState extends HomeState {
  final CheckDocumentResult? data;
  final bool isActivated;

  HomeCheckedUserProfileState({required this.data, required this.isActivated});
}

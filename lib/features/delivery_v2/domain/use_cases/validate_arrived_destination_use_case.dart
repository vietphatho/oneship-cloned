import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class ValidateArrivedDestinationUseCase {
  ValidateArrivedDestinationUseCase();

  // base on target location in LocationManager
  // Future<bool> call({int limit = Constant.limitDistance}) async {
  //   return await LocationManager.hasDistanceArrived(limit: limit);
  // }

  // base on param
  bool call({required LatLng desCoor, LatLng? curCoor}) {
    final currentCoor =
        kDebugMode ? desCoor : (curCoor ?? LocationManager.currentLocation);
    if (currentCoor == null) return false;

    final distance =
        Geolocator.distanceBetween(
          currentCoor.latitude,
          currentCoor.longitude,
          desCoor.latitude,
          desCoor.longitude,
        ).round();

    return distance <= Constant.limitDistance;
  }
}

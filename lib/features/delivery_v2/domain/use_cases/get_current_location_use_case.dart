import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class GetCurrentLocationUseCase {
  const GetCurrentLocationUseCase();

  Future<LatLng?> get({
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    LatLng? curLocation = await LocationManager.getLocation(accuracy: accuracy);
    curLocation = curLocation ?? LocationManager.currentLocation;
    return curLocation;
  }

  Future<CoordinatesEntity?> getAndParseEntity({
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    var result = await get(accuracy: accuracy);
    return result != null ? CoordinatesEntity.fromLatLng(result) : null;
  }
}

import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/features/delivery/data/models/lat_lng_model.dart';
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

  Future<LatLngModel?> getAndParseToModel({
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    var result = await get(accuracy: accuracy);
    return result != null ? LatLngModel.fromLatLng(result) : null;
  }
}

import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class FocusDestinationUseCase {
  Future<void> call({
    required VietmapController mapCtrl,
    required LatLng desCoor,
    double bearing = 0.0,
    double tilt = 0.0,
  }) async {
    await mapCtrl.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: desCoor,
          zoom: Constant.defaultMapZoomValue,
          bearing: bearing,
          tilt: tilt,
        ),
      ),
      duration: Constant.animatedMapCameraDur,
    );
  }
}

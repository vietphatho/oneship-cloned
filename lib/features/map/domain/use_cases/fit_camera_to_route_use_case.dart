import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class FitCameraToRouteUseCase {
  FitCameraToRouteUseCase();

  Future<void> call({
    required VietmapController mapCtrl,
    required List<LatLng> routePoints,
  }) async {
    if (routePoints.length <= 1) return;

    final bounds = LatLngBounds(
      southwest: LatLng(
        routePoints.map((p) => p.latitude).reduce((a, b) => a < b ? a : b) -
            0.0005,
        routePoints.map((p) => p.longitude).reduce((a, b) => a < b ? a : b) -
            0.0005,
      ),
      northeast: LatLng(
        routePoints.map((p) => p.latitude).reduce((a, b) => a > b ? a : b) +
            0.0005,
        routePoints.map((p) => p.longitude).reduce((a, b) => a > b ? a : b) +
            0.0005,
      ),
    );

    await mapCtrl.animateCamera(
      CameraUpdate.newLatLngBounds(
        bounds,
        top: 120,
        bottom: 120,
        left: AppDimensions.xLargeSpacing,
        right: AppDimensions.xLargeSpacing,
      ),
      duration: Constant.animatedMapCameraDur,
    );
  }
}

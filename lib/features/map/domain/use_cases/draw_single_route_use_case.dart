import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/draw_polyline_arrow.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class DrawSingleRouteUseCase {
  DrawSingleRouteUseCase();

  Future<void> call({
    required VietmapController mapCtrl,
    required List<LatLng> routesGeometry,
  }) async {
    await Future.wait([
      mapCtrl.addPolyline(
        PolylineOptions(
          geometry: routesGeometry,
          polylineColor: Colors.blue,
          polylineWidth: 6.0,
          polylineOpacity: 1,
        ),
      ),
      DrawPolyline.drawArrows(mapCtrl, routesGeometry),
    ]);
  }
}

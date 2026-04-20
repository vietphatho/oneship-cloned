import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/polyline_arrow_utils.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class DrawPolyline {
  // Constants
  static const String _arrowAssetPath = ImagePath.arrow;
  static const String _arrowSourceId = 'arrow-source';
  static const String _arrowLayerId = 'arrow-layer';
  static const String _arrowImageId = 'arrow-icon';
  static const String _mainRouteSourceId = 'main-route-source';
  static const String _mainRouteLayerId = 'main-route-layer';
  static const String _altRouteSourceId = 'alt-route-source';
  static const String _altRouteLayerId = 'alt-route-layer';
  static const String _belowLayerId = 'boundary_province';

  // State
  static bool _arrowImageLoaded = false;

  static Future<void> addRouteLayer(
    VietmapController controller,
    List<LatLng> points, {
    bool isMain = false,
  }) async {
    if (points.isEmpty) return;

    final sourceId = isMain ? _mainRouteSourceId : _altRouteSourceId;
    final layerId = isMain ? _mainRouteLayerId : _altRouteLayerId;

    final geojson = {
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'geometry': {
            'type': 'LineString',
            'coordinates':
                points.map((p) => [p.longitude, p.latitude]).toList(),
          },
          'properties': {},
        },
      ],
    };

    try {
      await controller.addGeoJsonSource(sourceId, geojson);
      await controller.addLineLayer(
        sourceId,
        layerId,
        LineLayerProperties(
          lineColor:
              isMain
                  ? Colors.blueAccent.toHexStringRGB()
                  : Colors.grey.withValues(alpha: 0.7).toHexStringRGB(),
          lineWidth: isMain ? 8.0 : 6.0,
          lineCap: 'round',
          lineJoin: 'round',
        ),
        belowLayerId: _belowLayerId,
      );
    } catch (_) {}
  }

  static Future<void> drawArrows(
    VietmapController controller,
    List<LatLng> points,
  ) async {
    if (points.isEmpty) return;

    final zoom = controller.cameraPosition?.zoom ?? 15;
    final arrows = PolylineArrowUtils.generateArrowsAlongPolyline(points, zoom);
    if (arrows.isEmpty) return;

    try {
      await _loadArrowImage(controller);

      final geojson = {
        'type': 'FeatureCollection',
        'features':
            arrows
                .map(
                  (a) => {
                    'type': 'Feature',
                    'geometry': {
                      'type': 'Point',
                      'coordinates': [
                        a.position.longitude,
                        a.position.latitude,
                      ],
                    },
                    'properties': {'bearing': a.bearing - 90},
                  },
                )
                .toList(),
      };

      await controller.addGeoJsonSource(_arrowSourceId, geojson);
      await controller.addSymbolLayer(
        _arrowSourceId,
        _arrowLayerId,
        SymbolLayerProperties(
          iconImage: _arrowImageId,
          iconSize: PolylineArrowUtils.getArrowSizeForZoom(zoom),
          iconRotate: ['get', 'bearing'],
          iconRotationAlignment: 'map',
          iconPitchAlignment: 'map',
        ),
        belowLayerId: _belowLayerId,
      );
    } catch (_) {}
  }

  static Future<void> _loadArrowImage(VietmapController controller) async {
    if (_arrowImageLoaded) return;
    try {
      final data = await rootBundle.load(_arrowAssetPath);
      await controller.addImage(_arrowImageId, data.buffer.asUint8List());
      _arrowImageLoaded = true;
    } catch (_) {}
  }

  static Future<void> clearAll(VietmapController controller) async {
    try {
      await controller.removeLayer(_arrowLayerId);
      await controller.removeLayer(_altRouteLayerId);
      await controller.removeLayer(_mainRouteLayerId);
      await controller.removeLayer(_belowLayerId);

      await controller.removeSource(_arrowSourceId);
      await controller.removeSource(_altRouteSourceId);
      await controller.removeSource(_mainRouteSourceId);
      await controller.removeSource(_arrowSourceId);

      await controller.removeImageSource(_arrowImageId);
      _arrowImageLoaded = false;
    } catch (_) {}
  }
}

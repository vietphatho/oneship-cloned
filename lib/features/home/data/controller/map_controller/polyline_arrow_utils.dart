import 'dart:math' as math;

import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class ArrowData {
  final LatLng position;
  final double bearing;

  const ArrowData({required this.position, required this.bearing});
}

class _ZoomConfig {
  final double maxZoom;
  final double interval;
  final double iconSize;

  const _ZoomConfig(this.maxZoom, this.interval, this.iconSize);
}

class PolylineArrowUtils {
  // Zoom configs: (maxZoom, intervalMeters, iconSize)
  // Increased intervals to reduce arrow density
  static const List<_ZoomConfig> _zoomConfigs = [
    _ZoomConfig(8, 7000, 0.05), // 50km interval at very low zoom
    _ZoomConfig(10, 3500, 0.06), // 20km interval
    _ZoomConfig(12, 1750, 0.06), // 10km interval
    _ZoomConfig(14, 875, 0.07), // 5km interval
    _ZoomConfig(16, 437, 0.07), // 2km interval
    _ZoomConfig(18, 218, 0.08), // 1km interval
    _ZoomConfig(20, 109, 0.08), // 500m interval
  ];

  static const double _defaultInterval = 200; // 200m for very high zoom
  static const double _defaultIconSize = 0.15;
  static const double _earthRadiusMeters = 6371000;
  static const double _degreesToRadians = math.pi / 180;
  static const double _radiansToDegrees = 180 / math.pi;

  static double getArrowIntervalForZoom(double zoom) {
    for (final config in _zoomConfigs) {
      if (zoom <= config.maxZoom) return config.interval;
    }
    return _defaultInterval;
  }

  static double getArrowSizeForZoom(double zoom) {
    for (final config in _zoomConfigs) {
      if (zoom <= config.maxZoom) return config.iconSize - 0.02;
    }
    return _defaultIconSize;
  }

  static List<ArrowData> generateArrowsAlongPolyline(
    List<LatLng> polyline,
    double zoomLevel,
  ) {
    if (polyline.length < 2) return const [];

    final interval = getArrowIntervalForZoom(zoomLevel);
    final arrows = <ArrowData>[];
    var distanceSinceLastArrow = interval / 2;

    for (var i = 0; i < polyline.length - 1; i++) {
      final segment = _processSegment(
        from: polyline[i],
        to: polyline[i + 1],
        interval: interval,
        distanceSinceLastArrow: distanceSinceLastArrow,
      );

      arrows.addAll(segment.arrows);
      distanceSinceLastArrow = segment.remainingDistance;
    }
    return arrows;
  }

  static _SegmentResult _processSegment({
    required LatLng from,
    required LatLng to,
    required double interval,
    required double distanceSinceLastArrow,
  }) {
    final segmentDistance = _calculateDistance(from, to);
    if (segmentDistance == 0) {
      return _SegmentResult([], distanceSinceLastArrow);
    }

    final bearing = _calculateBearing(from, to);
    final arrows = <ArrowData>[];
    var distanceAlongSegment = 0.0;
    var currentDistanceSinceArrow = distanceSinceLastArrow;

    while (distanceAlongSegment + (interval - currentDistanceSinceArrow) <=
        segmentDistance) {
      distanceAlongSegment += interval - currentDistanceSinceArrow;

      final fraction = distanceAlongSegment / segmentDistance;
      arrows.add(
        ArrowData(
          position: _interpolatePoint(from, to, fraction),
          bearing: bearing,
        ),
      );

      currentDistanceSinceArrow = 0;
    }

    final remainingDistance =
        currentDistanceSinceArrow + segmentDistance - distanceAlongSegment;
    return _SegmentResult(arrows, remainingDistance);
  }

  /// Calculates bearing (direction) from one point to another in degrees
  static double _calculateBearing(LatLng from, LatLng to) {
    final lat1 = from.latitude * _degreesToRadians;
    final lat2 = to.latitude * _degreesToRadians;
    final dLon = (to.longitude - from.longitude) * _degreesToRadians;

    final y = math.sin(dLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);

    return (math.atan2(y, x) * _radiansToDegrees + 360) % 360;
  }

  /// Calculates distance between two points using Haversine formula (meters)
  static double _calculateDistance(LatLng from, LatLng to) {
    final dLat = (to.latitude - from.latitude) * _degreesToRadians;
    final dLon = (to.longitude - from.longitude) * _degreesToRadians;
    final lat1 = from.latitude * _degreesToRadians;
    final lat2 = to.latitude * _degreesToRadians;

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    return _earthRadiusMeters * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// Interpolates a point between two LatLng positions
  static LatLng _interpolatePoint(LatLng from, LatLng to, double fraction) {
    return LatLng(
      from.latitude + (to.latitude - from.latitude) * fraction,
      from.longitude + (to.longitude - from.longitude) * fraction,
    );
  }
}

/// Result of processing a polyline segment
class _SegmentResult {
  final List<ArrowData> arrows;
  final double remainingDistance;

  const _SegmentResult(this.arrows, this.remainingDistance);
}

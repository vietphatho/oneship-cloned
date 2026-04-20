import 'dart:math';

import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class SnapToRouteOptimization {
  SnapToRouteOptimization._();

  static int lastSnappedIndex = 0;

  static LatLng snap({
    required LatLng gps,
    List<LatLng>? route,
    double maxSnapDistance = Constant.minDistanceToSnapRoute,
  }) {
    if (route == null) return gps;

    try {
      double minDist = double.infinity;
      LatLng bestPoint = gps;
      int bestIndex = lastSnappedIndex;

      final start = max(0, lastSnappedIndex - 20);
      final end = min(route.length - 2, lastSnappedIndex + 50);

      for (int i = start; i <= end; i++) {
        final p = _closestPointOnSegment(gps, route[i], route[i + 1]);

        final d = _haversineDistance(gps, p);
        if (d < minDist) {
          minDist = d;
          bestPoint = p;
          bestIndex = i;
        }
      }

      // 🚨 GPS quá xa route → KHÔNG snap
      if (minDist > maxSnapDistance) {
        return gps;
      }

      lastSnappedIndex = bestIndex;
      return bestPoint;
    } catch (e) {
      return gps;
    }
  }

  static void reset() {
    lastSnappedIndex = 0;
  }

  ////

  static double _haversineDistance(LatLng p1, LatLng p2) {
    const earthRadius = 6371000.0; // mét

    final lat1 = p1.latitude * pi / 180;
    final lon1 = p1.longitude * pi / 180;
    final lat2 = p2.latitude * pi / 180;
    final lon2 = p2.longitude * pi / 180;

    final dLat = lat2 - lat1;
    final dLon = lon2 - lon1;

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  static LatLng _closestPointOnSegment(LatLng p, LatLng a, LatLng b) {
    final ax = a.latitude;
    final ay = a.longitude;
    final bx = b.latitude;
    final by = b.longitude;

    final dx = bx - ax;
    final dy = by - ay;

    if (dx == 0 && dy == 0) return a;

    final t =
        ((p.latitude - ax) * dx + (p.longitude - ay) * dy) /
        (dx * dx + dy * dy);

    final clampedT = t.clamp(0.0, 1.0);

    return LatLng(ax + clampedT * dx, ay + clampedT * dy);
  }
}

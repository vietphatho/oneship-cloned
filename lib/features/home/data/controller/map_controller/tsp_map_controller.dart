import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/image_handler.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/route_path.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/draw_polyline_arrow.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

/// Controller class to handle all TSP map operations and route drawing

@lazySingleton
class TspMapController {
  VietmapController? _mapController;
  List<LatLng>? _currentRoute;
  List<LatLng>? get currentRoute => _currentRoute;

  VietmapController? get mapController => _mapController;

  void setMapController(VietmapController controller) async {
    _mapController = controller;
  }

  // /// Draw route with different colors for each segment between waypoints
  // Future<void> drawSegmentedRoute(
  //   List<LatLng> routePoints,
  //   List<int> waypointIndices,
  // ) async {
  //   if (_mapController == null || routePoints.isEmpty) return;

  //   // Remove existing route lines
  //   await _mapController!.clearPolylines();

  //   // Draw each segment with different colors
  //   await _drawRouteSegments(routePoints, waypointIndices);

  //   // Fit camera to show the route
  //   await fitCameraToRoute(routePoints);
  // }

  /// Draw route with single color (traditional style)
  Future<void> _drawSingleColorRoute(List<LatLng> routesGeometry) async {
    if (_mapController == null) return;
    await Future.wait([
      _mapController!.addPolyline(
        PolylineOptions(
          geometry: routesGeometry,
          polylineColor: AppColors.neutral1,
          polylineWidth: AppDimensions.routeStrokeWidth,
          polylineOpacity: 1,
          polylineGapWidth: AppDimensions.routeWidth,
        ),
      ),
      _mapController!.addPolyline(
        PolylineOptions(
          geometry: routesGeometry,
          polylineColor: AppColors.routeLineColor,
          polylineWidth: AppDimensions.routeWidth,
          polylineOpacity: 1,
        ),
      ),
      // _mapController!.animateCamera(CameraUpdate.tiltTo(30)),
      fitCameraToRoute(routesGeometry),
      DrawPolyline.drawArrows(mapController!, routesGeometry),
    ]);
  }

  Future<void> clearRoute() async {
    if (_mapController == null) return;
    _currentRoute = null;
    await Future.wait([
      DrawPolyline.clearAll(_mapController!),
      _mapController!.clearPolylines(),
    ]);
  }

  // /// Extract waypoint indices from instructions where sign = 5 (waypoint arrival)
  // List<int> getWaypointIndices(
  //   List<Instruction> instructions,
  //   int routePointsLength,
  // ) {
  //   final waypointIndices = <int>[];

  //   for (int i = 0; i < instructions.length; i++) {
  //     final instruction = instructions[i];
  //     // Look for waypoint arrival indicators
  //     // sign = 5 typically indicates waypoint arrival
  //     // Also check for destination-related signs (sign = 4 is often destination)
  //     if ((instruction.sign == 5 || instruction.sign == 4) &&
  //         instruction.interval.isNotEmpty) {
  //       final waypointIndex = instruction.interval[0];
  //       waypointIndices.add(waypointIndex);
  //     }
  //   }

  //   // Sort indices
  //   waypointIndices.sort();

  //   // Always include start point (0) if not already there
  //   if (waypointIndices.isEmpty || waypointIndices.first != 0) {
  //     waypointIndices.insert(0, 0);
  //   }
  //   // Add final index if not already there
  //   final lastIndex = routePointsLength - 1;
  //   if (waypointIndices.isEmpty || waypointIndices.last != lastIndex) {
  //     waypointIndices.add(lastIndex);
  //   }
  //   return waypointIndices;
  // }

  // /// Draw route segments with different colors
  // Future<void> _drawRouteSegments(
  //   List<LatLng> routePoints,
  //   List<int> waypointIndices,
  // ) async {
  //   for (int i = waypointIndices.length - 2; i >= 0; i--) {
  //     final startIndex = waypointIndices[i];
  //     final endIndex = waypointIndices[i + 1];

  //     if (startIndex < routePoints.length && endIndex < routePoints.length) {
  //       // Đảo ngược điểm trong đoạn
  //       final segmentPoints =
  //           routePoints.sublist(startIndex, endIndex + 1).reversed.toList();

  //       final color =
  //           segmentColors[(waypointIndices.length - 2 - i) %
  //               segmentColors.length];
  //       await _mapController!.addPolyline(
  //         PolylineOptions(
  //           geometry: segmentPoints,
  //           polylineColor: color,
  //           polylineWidth: 6.0,
  //           polylineOpacity: 1,
  //         ),
  //       );
  //     }
  //   }
  // }

  /// Fit camera to show all route points
  Future<void> fitCameraToRoute(List<LatLng> routePoints) async {
    if (_mapController == null || routePoints.length <= 1) return;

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

    await _mapController?.animateCamera(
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

  /// Clear all map overlays
  Future<void> clearMap() async {
    await _mapController?.clearSymbols();
    await _mapController?.clearPolylines();
    await DrawPolyline.clearAll(_mapController!);
    _currentRoute = null;
  }

  // /// Animate camera to show waypoints
  // Future<void> fitCameraToWaypoints(List<LatLng> waypoints) async {
  //   if (_mapController == null || waypoints.isEmpty) return;

  //   if (waypoints.length == 1) {
  //     await _mapController!.animateCamera(
  //       CameraUpdate.newLatLngZoom(waypoints.first, 16.0),
  //     );
  //   } else {
  //     final bounds = LatLngBounds(
  //       southwest: LatLng(
  //         waypoints.map((w) => w.latitude).reduce((a, b) => a < b ? a : b) -
  //             0.0005,
  //         waypoints.map((w) => w.longitude).reduce((a, b) => a < b ? a : b) -
  //             0.0005,
  //       ),
  //       northeast: LatLng(
  //         waypoints.map((w) => w.latitude).reduce((a, b) => a > b ? a : b) +
  //             0.0005,
  //         waypoints.map((w) => w.longitude).reduce((a, b) => a > b ? a : b) +
  //             0.0005,
  //       ),
  //     );

  //     await _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds));
  //   }
  // }

  Future<void> calculateTspRoute(
    RoutePath? routePath,
    BuildContext context,
  ) async {
    try {
      final coordinates = routePath?.points?.coordinates ?? [];
      final routesGeometry =
          coordinates.map((coor) => _formatLatLng(coor)).toList();
      _currentRoute = routesGeometry;
      await _drawSingleColorRoute(routesGeometry);
    } catch (e) {
      if (!context.mounted) return;
      CustomDialog.showErrorDialog(context, message: "error_routing");
    }
  }

  Future<Symbol> addSymbols(LatLng geometry, String icon) async {
    return await _mapController!.addSymbol(
      SymbolOptions(geometry: geometry, iconImage: icon, iconSize: 0.25),
    );
  }

  Future<Symbol> createDeliveryMarker({
    required int index,
    required LatLng geometry,
    String? ordId,
  }) async {
    final bytes = await ImageHandler.createNumberMarker(number: index + 1);
    await _mapController?.addImage("destination_$index", bytes);
    return await _mapController!.addSymbol(
      SymbolOptions(
        geometry: geometry,
        iconImage: "destination_$index",
        iconSize: 0.25,
      ),
      {"ordId": ordId},
    );
  }

  // Future<void> fitCameraToLocation(
  //   LatLng location, {
  //   double bearing = 0.0,
  //   double tilt = 0.0,
  // }) async {
  //   await _mapController?.animateCamera(
  //     CameraUpdate.newCameraPosition(
  //       CameraPosition(
  //         target: location,
  //         zoom: Constant.defaultMapZoomValue,
  //         bearing: bearing,
  //         tilt: _mapController?.cameraPosition?.tilt ?? 0.0,
  //       ),
  //     ),
  //     duration: Constant.animatedMapCameraDur,
  //   );
  // }

  Future<void> removeSymbol(Symbol symbol) async {
    await _mapController!.removeSymbol(symbol);
  }

  LatLng _formatLatLng(List<double> coordinates) {
    return LatLng(coordinates[1], coordinates[0]);
  }

  // Future<bool> isLatLngInsideSafeArea(LatLng latLng) async {
  //   final media = MediaQuery.of(AppNavigator.globalContext);
  //   final dpr = media.devicePixelRatio;

  //   final screenWidth = media.size.width * dpr;
  //   final screenHeight = media.size.height * dpr;

  //   final usableTop = 0;
  //   final usableBottom = screenHeight - kBottomNavigationBarHeight;
  //   final usableLeft = 0;
  //   final usableRight = screenWidth;

  //   final point = await mapController!.toScreenLocation(latLng);
  //   return point.x >= usableLeft &&
  //       point.y >= usableTop &&
  //       point.x <= usableRight &&
  //       point.y <= usableBottom;
  // }
}

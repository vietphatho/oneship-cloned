// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:oneship_mobile/core/base/base_import_components.dart';
// import 'package:oneship_mobile/core/themes/app_theme.dart';
// import 'package:oneship_mobile/core/utils/image_path.dart';
// import 'package:oneship_mobile/di/injection_container.dart';
// import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
// import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
// import 'package:oneship_mobile/features/home/presentation/bloc/home_state.dart';
// import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

// class MyLocationPointer extends StatelessWidget {
//   const MyLocationPointer({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final HomeBloc homeBloc = getIt.get();
//     final TspMapController tspMapController = getIt.get();

//     return BlocBuilder<HomeBloc, HomeState>(
//       bloc: homeBloc,
//       buildWhen: (_, state) => state is UserLocationState,
//       builder: (context, state) {
//         final snappedCoor =
//             state is UserLocationState
//                 ? state.curPos
//                 : homeBloc.currentLocation;

//         return _AnimatedLocationPointer(
//           snappedCoor: snappedCoor!,
//           mapController: tspMapController,
//         );
//       },
//     );
//   }
// }

// class _UserMarker extends StatelessWidget {
//   const _UserMarker();

//   final double _markerSize = AppDimensions.myLocationIconSize;

//   @override
//   Widget build(BuildContext context) {
//     var colorScheme = AppTheme.getColorScheme(context);

//     return Container(
//       decoration: BoxDecoration(
//         // boxShadow: [
//         //   BoxShadow(color: colorScheme.shadow, blurRadius: 12, spreadRadius: 1),
//         // ],
//         borderRadius: BorderRadius.circular(45),
//       ),
//       width: _markerSize,
//       height: _markerSize,
//       alignment: Alignment.center,
//       child: SvgPicture.asset(
//         ImagePath.iconRouting,
//         width: _markerSize,
//         height: _markerSize,
//       ),
//     );
//   }
// }

// class _AnimatedLocationPointer extends StatefulWidget {
//   final LatLng snappedCoor;
//   final TspMapController mapController;

//   const _AnimatedLocationPointer({
//     // super.key,
//     required this.snappedCoor,
//     required this.mapController,
//   });

//   @override
//   State<_AnimatedLocationPointer> createState() =>
//       _AnimatedLocationPointerState();
// }

// class _AnimatedLocationPointerState extends State<_AnimatedLocationPointer>
//     with SingleTickerProviderStateMixin {
//   late LatLng _oldCoor;
//   late AnimationController _controller;
//   late Animation<LatLng> _animation;

//   final HomeBloc homeBloc = getIt.get();

//   @override
//   void initState() {
//     super.initState();
//     _oldCoor = widget.snappedCoor;
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1000),
//     );
//     _animation = _LatLngTween(
//       begin: _oldCoor,
//       end: widget.snappedCoor,
//     ).animate(_controller);
//   }

//   @override
//   void didUpdateWidget(covariant _AnimatedLocationPointer oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.snappedCoor != oldWidget.snappedCoor) {
//       _animation = _LatLngTween(
//         begin: _oldCoor,
//         end: widget.snappedCoor,
//       ).animate(_controller)..addListener(_animationListener);
//       _controller.forward(from: 0).then((_) {
//         _oldCoor = widget.snappedCoor;
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _animation.removeListener(_animationListener);
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final latLng = _animation.value;
//     return BlocBuilder<HomeBloc, HomeState>(
//       bloc: homeBloc,
//       buildWhen: (_, cur) => cur is UserHeadingState,
//       builder: (context, state) {
//         final bearing =
//             state is UserHeadingState ? state.heading : homeBloc.lastHeading;

//         return StaticMarkerLayer(
//           markers: [
//             StaticMarker(
//               bearing: bearing,
//               child: const _UserMarker(),
//               latLng: latLng,
//               width: AppDimensions.myLocationIconSize,
//               height: AppDimensions.myLocationIconSize,
//             ),
//           ],
//           mapController: widget.mapController.mapController!,
//         );
//       },
//     );
//   }

//   void _animationListener() {
//     setState(() {});
//   }
// }

// class _LatLngTween extends Tween<LatLng> {
//   _LatLngTween({required LatLng begin, required LatLng end})
//     : super(begin: begin, end: end);

//   @override
//   LatLng lerp(double t) => LatLng(
//     begin!.latitude + (end!.latitude - begin!.latitude) * t,
//     begin!.longitude + (end!.longitude - begin!.longitude) * t,
//   );
// }

import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_state.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

// class MyLocationPointer extends StatelessWidget {
//   const MyLocationPointer({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final homeBloc = getIt<HomeBloc>();
//     final mapController = getIt<TspMapController>();

//     return BlocBuilder<HomeBloc, HomeState>(
//       bloc: homeBloc,
//       buildWhen:
//           (_, state) =>
//               state is UserLocationState || state is HomeConnectionState,
//       builder: (context, state) {
//         var coor =
//             (state is UserLocationState)
//                 ? state.curPos
//                 : homeBloc.currentLocation;

//         return _AnimatedLocationPointer(
//           snappedCoor: coor!,
//           mapController: mapController,
//         );
//       },
//     );
//   }
// }

// class _AnimatedLocationPointer extends StatefulWidget {
//   final LatLng snappedCoor;
//   final TspMapController mapController;

//   const _AnimatedLocationPointer({
//     required this.snappedCoor,
//     required this.mapController,
//   });

//   @override
//   State<_AnimatedLocationPointer> createState() =>
//       _AnimatedLocationPointerState();
// }

// class _AnimatedLocationPointerState extends State<_AnimatedLocationPointer> {
//   static const _fps = 8;
//   static const _frameMs = 1000 ~/ _fps;

//   /// Ignore tiny GPS drift
//   static const _minMoveDistanceInMeter = 3.0;

//   /// Ignore tiny heading noise
//   static const _minHeadingDelta = 5.0;

//   final HomeBloc homeBloc = getIt();

//   Timer? _timer;

//   late LatLng _displayLatLng;
//   late LatLng _targetLatLng;

//   double _bearing = 0;

//   DateTime _lastTick = DateTime.now();

//   @override
//   void initState() {
//     super.initState();

//     _displayLatLng = widget.snappedCoor;
//     _targetLatLng = widget.snappedCoor;
//     _bearing = homeBloc.lastHeading;

//     _startTicker();
//   }

//   @override
//   void didUpdateWidget(covariant _AnimatedLocationPointer oldWidget) {
//     super.didUpdateWidget(oldWidget);

//     if (_timer?.isActive == false) {
//       _startTicker();
//     }

//     final distance = _distanceInMeter(
//       oldWidget.snappedCoor,
//       widget.snappedCoor,
//     );

//     /// Ignore GPS drift when standing still
//     if (distance < _minMoveDistanceInMeter) {
//       return;
//     }

//     _targetLatLng = widget.snappedCoor;
//   }

//   void _startTicker() {
//     _timer?.cancel();

//     _timer = Timer.periodic(const Duration(milliseconds: _frameMs), (_) {
//       if (!mounted) return;
//       if (!homeBloc.isSocketConnected) {
//         _timer?.cancel();
//         return;
//       }

//       final now = DateTime.now();
//       final dt = now.difference(_lastTick).inMilliseconds / 1000.0;

//       _lastTick = now;

//       /// Smooth interpolation factor
//       final t = (dt * 6).clamp(0.0, 1.0);

//       final nextLat = _lerp(_displayLatLng.latitude, _targetLatLng.latitude, t);

//       final nextLng = _lerp(
//         _displayLatLng.longitude,
//         _targetLatLng.longitude,
//         t,
//       );

//       final nextPos = LatLng(nextLat, nextLng);

//       /// Skip repaint if almost unchanged
//       final moveDelta = _distanceInMeter(_displayLatLng, nextPos);

//       if (moveDelta < 0.5) {
//         return;
//       }

//       _displayLatLng = nextPos;

//       final heading = homeBloc.lastHeading;

//       /// Reduce compass jitter
//       if ((_bearing - heading).abs() >= _minHeadingDelta) {
//         _bearing = heading;
//       }

//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return RepaintBoundary(
//       child: StaticMarkerLayer(
//         mapController: widget.mapController.mapController!,
//         markers: [
//           StaticMarker(
//             latLng: _displayLatLng,
//             width: AppDimensions.myLocationIconSize,
//             height: AppDimensions.myLocationIconSize,
//             bearing: _bearing,
//             child: const _UserMarker(),
//           ),
//         ],
//       ),
//     );
//   }

//   double _lerp(double a, double b, double t) {
//     return a + (b - a) * t;
//   }

//   double _distanceInMeter(LatLng a, LatLng b) {
//     const meterPerDegree = 111139.0;

//     final dx = (a.latitude - b.latitude) * meterPerDegree;
//     final dy = (a.longitude - b.longitude) * meterPerDegree;

//     return sqrt(dx * dx + dy * dy);
//   }
// }

class _UserMarker extends StatelessWidget {
  const _UserMarker();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      ImagePath.iconMyLocation,
      width: AppDimensions.myLocationIconSize,
      height: AppDimensions.myLocationIconSize,
    );
  }
}

class MyLocationPointer extends StatelessWidget {
  const MyLocationPointer({super.key});

  @override
  Widget build(BuildContext context) {
    final homeBloc = getIt<HomeBloc>();
    final MapBloc mapBloc = getIt.get();

    return BlocConsumer<MapBloc, MapState>(
      bloc: mapBloc,
      listenWhen: (pre, cur) => pre.currentLocation != cur.currentLocation,
      listener: (context, state) {
        if (state.currentLocation != null) {
          homeBloc.updateShipperCoordinates(state.currentLocation!);
        }
      },
      buildWhen: (pre, cur) {
        return pre.currentLocation != cur.currentLocation ||
            pre.heading != cur.heading;
      },
      builder: (context, state) {
        var coor = state.currentLocation ?? LocationManager.currentLocation;

        return _AnimatedLocationPointer(latLng: coor!, heading: state.heading);
      },
    );
  }
}

class _AnimatedLocationPointer extends StatefulWidget {
  final LatLng latLng;
  final double heading;

  const _AnimatedLocationPointer({required this.latLng, required this.heading});

  @override
  State<_AnimatedLocationPointer> createState() =>
      _AnimatedLocationPointerState();
}

class _AnimatedLocationPointerState extends State<_AnimatedLocationPointer> {
  static const _minMoveDistance = 3.0;
  static const _minHeadingDelta = 5.0;

  late LatLng _displayLatLng;
  late double _displayHeading;

  @override
  void initState() {
    super.initState();

    _displayLatLng = widget.latLng;
    _displayHeading = widget.heading;
  }

  @override
  void didUpdateWidget(covariant _AnimatedLocationPointer oldWidget) {
    super.didUpdateWidget(oldWidget);

    bool shouldUpdate = false;

    /// POSITION

    final moveDistance = _distanceInMeter(_displayLatLng, widget.latLng);

    if (moveDistance >= _minMoveDistance) {
      _displayLatLng = widget.latLng;
      shouldUpdate = true;
    }

    /// HEADING

    final headingDelta = (_displayHeading - widget.heading).abs();

    if (headingDelta >= _minHeadingDelta) {
      _displayHeading = widget.heading;
      shouldUpdate = true;
    }

    if (shouldUpdate) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: StaticMarkerLayer(
        markers: [
          StaticMarker(
            latLng: _displayLatLng,
            bearing: _displayHeading,
            width: AppDimensions.myLocationIconSize,
            height: AppDimensions.myLocationIconSize,
            child: const _UserMarker(),
          ),
        ],
        mapController: getIt<MapBloc>().state.mapCtrl!,
      ),
    );
  }

  double _distanceInMeter(LatLng a, LatLng b) {
    const meterPerDegree = 111139.0;

    final dx = (a.latitude - b.latitude) * meterPerDegree;

    final dy = (a.longitude - b.longitude) * meterPerDegree;

    return sqrt(dx * dx + dy * dy);
  }
}

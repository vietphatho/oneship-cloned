import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class MarkerData {
  final LatLng latLng;
  final double heading;

  const MarkerData({required this.latLng, required this.heading});
}

class MyLocationPointer extends StatelessWidget {
  const MyLocationPointer({super.key});

  @override
  Widget build(BuildContext context) {
    final MapBloc mapBloc = getIt.get();

    return BlocSelector<MapBloc, MapState, VietmapController?>(
      bloc: mapBloc,
      selector: (mapState) => mapState.mapCtrl,
      builder: (context, mapCtrl) {
        if (mapCtrl == null) return const SizedBox();

        return const DynamicPointer();

        // return BlocBuilder<HomeBloc, HomeState>(
        //   bloc: homeBloc,
        //   buildWhen: (_, state) {
        //     return state is UserLocationState || state is UserHeadingState;
        //   },
        //   builder: (context, state) {
        //     var coor =
        //         (state is UserLocationState)
        //             ? state.curPos
        //             : homeBloc.currentLocation;

        //     return _AnimatedLocationPointer(
        //       latLng: coor!,
        //       heading: homeBloc.lastHeading,
        //     );
        //   },
        // );
      },
    );
  }
}

class DynamicPointer extends StatelessWidget {
  const DynamicPointer({super.key});

  @override
  Widget build(BuildContext context) {
    final MapBloc _mapBloc = getIt.get();

    return BlocBuilder<MapBloc, MapState>(
      bloc: _mapBloc,
      buildWhen:
          (previous, current) =>
              previous.isFollowingPointer != current.isFollowingPointer ||
              previous.trackCameraPosition != current.trackCameraPosition,
      builder: (context, state) {
        if (state.isFollowingPointer) {
          return IgnorePointer(
            child: Center(
              child: Image.asset(
                ImagePath.iconMyLocation,
                width: AppDimensions.myLocationIconSize,
                height: AppDimensions.myLocationIconSize,
              ),
            ),
          );
        }

        return BlocBuilder<MapBloc, MapState>(
          bloc: _mapBloc,
          buildWhen:
              (previous, current) =>
                  previous.curLocation != current.curLocation ||
                  previous.curHeading != current.curHeading,
          builder: (context, state) {
            var coor = state.curLocation ?? LocationManager.currentLocation;

            return _AnimatedLocationPointer(
              latLng: coor!,
              heading: state.curHeading,
            );
          },
        );
      },
    );
  }
}

// class _AnimatedLocationPointer extends StatefulWidget {
//   final LatLng latLng;
//   final double heading;

//   const _AnimatedLocationPointer({required this.latLng, required this.heading});

//   @override
//   State<_AnimatedLocationPointer> createState() =>
//       _AnimatedLocationPointerState();
// }

// class _AnimatedLocationPointerState extends State<_AnimatedLocationPointer> {
//   static const _minMoveDistance = 0.5;
//   static const _minHeadingDelta = 5.0;

//   late LatLng _displayLatLng;
//   late double _displayHeading;

//   @override
//   void initState() {
//     super.initState();

//     _displayLatLng = widget.latLng;
//     _displayHeading = widget.heading;
//   }

//   @override
//   void didUpdateWidget(covariant _AnimatedLocationPointer oldWidget) {
//     super.didUpdateWidget(oldWidget);

//     bool shouldUpdate = false;

//     /// POSITION

//     final moveDistance = Geolocator.distanceBetween(
//       _displayLatLng.latitude,
//       _displayLatLng.longitude,
//       widget.latLng.latitude,
//       widget.latLng.longitude,
//     );
//     // _distanceInMeter(_displayLatLng, widget.latLng);

//     if (moveDistance >= _minMoveDistance) {
//       _displayLatLng = widget.latLng;
//       shouldUpdate = true;
//     }

//     /// HEADING

//     final headingDelta = _headingDiff(_displayHeading, widget.heading);

//     if (headingDelta >= _minHeadingDelta) {
//       _displayHeading = widget.heading;
//       shouldUpdate = true;
//     }

//     if (shouldUpdate) {
//       setState(() {});
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // return UserLocationLayer(
//     //   mapController: getIt<TspMapController>().mapController!,
//     //   iconSize: AppDimensions.myLocationIconSize,
//     //   pulseColor: AppColors.primary,
//     // );
//     return RepaintBoundary(
//       child: StaticMarkerLayer(
//         markers: [
//           StaticMarker(
//             latLng: _displayLatLng,
//             bearing: _displayHeading,
//             width: AppDimensions.myLocationIconSize,
//             height: AppDimensions.myLocationIconSize,
//             child: const _UserMarker(),
//           ),
//         ],
//         mapController: getIt<TspMapController>().mapController!,
//       ),
//     );
//   }

//   double _distanceInMeter(LatLng a, LatLng b) {
//     const meterPerDegree = 111139.0;

//     final dx = (a.latitude - b.latitude) * meterPerDegree;

//     final dy = (a.longitude - b.longitude) * meterPerDegree;

//     return sqrt(dx * dx + dy * dy);
//   }

//   double _headingDiff(double a, double b) {
//     var diff = (a - b).abs() % 360;

//     if (diff > 180) {
//       diff = 360 - diff;
//     }

//     return diff;
//   }
// }

class _AnimatedLocationPointer extends StatefulWidget {
  final LatLng latLng;
  final double heading;

  const _AnimatedLocationPointer({required this.latLng, required this.heading});

  @override
  State<_AnimatedLocationPointer> createState() =>
      _AnimatedLocationPointerState();
}

class _AnimatedLocationPointerState extends State<_AnimatedLocationPointer> {
  static const _minMoveDistance = 0.5;
  static const _minHeadingDelta = 5.0;

  final MapBloc _mapBloc = getIt.get();
  late final ValueNotifier<MarkerData> markerNotifier;

  @override
  void initState() {
    super.initState();

    markerNotifier = ValueNotifier(
      MarkerData(latLng: widget.latLng, heading: widget.heading),
    );
  }

  @override
  void dispose() {
    markerNotifier.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _AnimatedLocationPointer oldWidget) {
    super.didUpdateWidget(oldWidget);

    final current = markerNotifier.value;

    bool shouldUpdate = false;

    var nextLatLng = current.latLng;

    var nextHeading = current.heading;

    /// POSITION

    final moveDistance = _distanceInMeter(current.latLng, widget.latLng);

    if (moveDistance >= _minMoveDistance) {
      nextLatLng = widget.latLng;

      shouldUpdate = true;
    }

    /// HEADING
    ///
    // final headingDelta = (_displayHeading - widget.heading).abs();

    final headingDelta = _headingDiff(current.heading, widget.heading);

    if (headingDelta >= _minHeadingDelta) {
      nextHeading = widget.heading;

      shouldUpdate = true;
    }

    if (shouldUpdate) {
      markerNotifier.value = MarkerData(
        latLng: nextLatLng,
        heading: nextHeading,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: markerNotifier,
      builder: (context, data, _) {
        return RepaintBoundary(
          child: StaticMarkerLayer(
            mapController: _mapBloc.state.mapCtrl!,
            markers: [
              StaticMarker(
                latLng: data.latLng,
                bearing: data.heading,
                width: AppDimensions.myLocationIconSize,
                height: AppDimensions.myLocationIconSize,
                child: const _UserMarker(),
              ),
            ],
          ),
        );
      },
    );
  }

  double _headingDiff(double a, double b) {
    var diff = (a - b).abs() % 360;

    if (diff > 180) {
      diff = 360 - diff;
    }

    return diff;
  }

  double _distanceInMeter(LatLng a, LatLng b) {
    const meterPerDegree = 111139.0;

    final dx = (a.latitude - b.latitude) * meterPerDegree;

    final dy =
        (a.longitude - b.longitude) *
        meterPerDegree *
        cos(a.latitude * pi / 180);

    return sqrt(dx * dx + dy * dy);
  }
}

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

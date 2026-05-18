import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_state.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class MyLocationPointer extends StatelessWidget {
  const MyLocationPointer({super.key});

  @override
  Widget build(BuildContext context) {
    final homeBloc = getIt<HomeBloc>();
    final MapBloc mapBloc = getIt.get();

    return BlocSelector<MapBloc, MapState, VietmapController?>(
      bloc: mapBloc,
      selector: (mapState) => mapState.mapCtrl,
      builder: (context, mapCtrl) {
        if (mapCtrl == null) return const SizedBox();

        return BlocBuilder<HomeBloc, HomeState>(
          bloc: homeBloc,
          buildWhen: (_, state) {
            return state is UserLocationState || state is UserHeadingState;
          },
          builder: (context, state) {
            var coor =
                (state is UserLocationState)
                    ? state.curPos
                    : homeBloc.currentLocation;

            return _AnimatedLocationPointer(
              latLng: coor!,
              heading: homeBloc.lastHeading,
            );
          },
        );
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
  static const _minMoveDistance = 0.5;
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
        mapController: getIt<TspMapController>().mapController!,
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

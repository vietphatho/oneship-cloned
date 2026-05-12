import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/snap_to_route_optimization.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class MyLocationPointer extends StatelessWidget {
  const MyLocationPointer({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeBloc homeBloc = getIt.get();
    final TspMapController tspMapController = getIt.get();
    return BlocBuilder<HomeBloc, HomeState>(
      bloc: homeBloc,
      buildWhen: (_, state) => state is UserLocationState,
      builder: (context, state) {
        final snappedCoor =
            state is UserLocationState
                ? state.curPos
                : homeBloc.currentLocation;
        return _AnimatedLocationPointer(
          snappedCoor: snappedCoor!,
          mapController: tspMapController,
        );
      },
    );
  }
}

class _UserMarker extends StatelessWidget {
  const _UserMarker();

  final double _markerSize = AppDimensions.myLocationIconSize;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: colorScheme.shadow, blurRadius: 12, spreadRadius: 1),
        ],
        borderRadius: BorderRadius.circular(45),
      ),
      width: _markerSize,
      height: _markerSize,
      alignment: Alignment.center,
      child: SvgPicture.asset(
        ImagePath.iconRouting,
        width: _markerSize,
        height: _markerSize,
      ),
    );
  }
}

class _AnimatedLocationPointer extends StatefulWidget {
  final LatLng snappedCoor;
  final TspMapController mapController;

  const _AnimatedLocationPointer({
    // super.key,
    required this.snappedCoor,
    required this.mapController,
  });

  @override
  State<_AnimatedLocationPointer> createState() =>
      _AnimatedLocationPointerState();
}

class _AnimatedLocationPointerState extends State<_AnimatedLocationPointer>
    with SingleTickerProviderStateMixin {
  late LatLng _oldCoor;
  late AnimationController _controller;
  late Animation<LatLng> _animation;

  @override
  void initState() {
    super.initState();
    _oldCoor = widget.snappedCoor;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _animation = _LatLngTween(
      begin: _oldCoor,
      end: widget.snappedCoor,
    ).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant _AnimatedLocationPointer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.snappedCoor != oldWidget.snappedCoor) {
      _animation = _LatLngTween(
        begin: _oldCoor,
        end: widget.snappedCoor,
      ).animate(_controller)..addListener(() {
        setState(() {});
      });
      _controller.forward(from: 0).then((_) {
        _oldCoor = widget.snappedCoor;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latLng = _animation.value;
    final HomeBloc homeBloc = getIt.get();
    return BlocBuilder<HomeBloc, HomeState>(
      bloc: homeBloc,
      buildWhen: (_, cur) => cur is UserHeadingState,
      builder: (context, state) {
        final bearing =
            state is UserHeadingState ? state.heading : homeBloc.lastHeading;
        return StaticMarkerLayer(
          markers: [
            StaticMarker(
              bearing: bearing,
              child: const _UserMarker(),
              latLng: latLng,
              width: AppDimensions.myLocationIconSize,
              height: AppDimensions.myLocationIconSize,
            ),
          ],
          mapController: widget.mapController.mapController!,
        );
      },
    );
  }
}

class _LatLngTween extends Tween<LatLng> {
  _LatLngTween({required LatLng begin, required LatLng end})
    : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) => LatLng(
    begin!.latitude + (end!.latitude - begin!.latitude) * t,
    begin!.longitude + (end!.longitude - begin!.longitude) * t,
  );
}

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final DeliveryBloc _deliveryBloc = getIt.get();
  final HomeBloc _homeBloc = getIt.get();
  final MapBloc _mapBloc = getIt.get();

  late TspMapController _tspMapController;
  late CameraPosition _initialCamPos;

  Timer? _idleTimer;
  bool? _lastIsDarkMode;

  void _enableTracking() {
    bool trackCameraPosition = _mapBloc.state.trackCameraPosition;
    if (trackCameraPosition) return;
    _mapBloc
      ..updateTrackingCameraPosition(isEnable: true)
      ..updateFollowingPointer(isEnable: false)
      ..stopSmoothLocation()
      ..stopSmoothHeading();
  }

  void _scheduleDisableTracking() {
    _idleTimer?.cancel();

    _idleTimer = Timer(Durations.extralong4, () {
      if (!mounted) return;
      _mapBloc.updateTrackingCameraPosition(isEnable: false);
      // ..updateFollowingPointer(isEnable: true);
    });
  }

  @override
  void initState() {
    super.initState();
    _tspMapController = getIt.get();
    _initialCamPos = CameraPosition(
      target: LocationManager.currentLocation!,
      zoom: Constant.defaultMapZoomValue,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadMapStyleIfNeeded();
  }

  void _loadMapStyleIfNeeded() {
    final isDarkMode = AppTheme.isDarkMode(context);
    if (_lastIsDarkMode == isDarkMode) return;

    _lastIsDarkMode = isDarkMode;
    _mapBloc.loadMapStyle(isDarkMode: isDarkMode);
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    // _tspMapController.mapController?.dispose();
    // _mapBloc.state.mapCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        _enableTracking();
      },

      onPointerMove: (_) {
        _enableTracking();
      },

      onPointerUp: (_) {
        _scheduleDisableTracking();
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<MapBloc, MapState>(
            bloc: _mapBloc,
            listenWhen:
                (previous, current) =>
                    previous.curLocation != current.curLocation,
            listener: _listenCurLocationChanged,
          ),
        ],
        child: BlocBuilder<MapBloc, MapState>(
          bloc: _mapBloc,
          buildWhen:
              (previous, current) =>
                  previous.trackCameraPosition != current.trackCameraPosition ||
                  previous.mapStyleAssets != current.mapStyleAssets,
          builder: (context, state) {
            if (state.mapStyleAssets.isEmpty) {
              return const SizedBox.expand();
            }

            return VietmapGL(
              rotateGesturesEnabled: true,
              trackCameraPosition: state.trackCameraPosition,
              // trackCameraPosition: false,
              logoEnabled: false,
              compassEnabled: false,
              myLocationTrackingMode: MyLocationTrackingMode.none,
              onMapClick: _onMapClicked,
              onCameraIdle: _scheduleDisableTracking,
              minMaxZoomPreference: const MinMaxZoomPreference(10, 20),
              styleString: state.mapStyleAssets,
              initialCameraPosition: _initialCamPos,
              onMapCreated: _onMapCreated,
            );
          },
        ),
      ),
    );
  }

  void _onMapCreated(VietmapController controller) async {
    _tspMapController.setMapController(controller);

    // refactor
    _mapBloc.setMapCtrl(controller);
  }

  void _onMapClicked(Point<double> point, LatLng coordinates) async {
    if (kDebugMode) {
      _deliveryBloc.confirmArrived(coordinates);
    }
  }

  void _listenCurLocationChanged(BuildContext context, MapState state) {
    if (state.curLocation != null) {
      _homeBloc.syncCurLocation(state.curLocation!);
    }
  }
}

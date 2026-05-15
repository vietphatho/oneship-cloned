import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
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
  // final HomeBloc _homeBloc = getIt.get();
  final MapBloc _mapBloc = getIt.get();

  late TspMapController _tspMapController;
  late CameraPosition _initialCamPos;
  String? apiKey;

  Timer? _idleTimer;

  void _enableTracking() {
    bool trackCameraPosition = _mapBloc.state.trackCameraPosition;
    if (trackCameraPosition) return;
    _mapBloc.updateTrackingCameraPosition(isEnable: true);
  }

  void _scheduleDisableTracking() {
    _idleTimer?.cancel();

    _idleTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _mapBloc.updateTrackingCameraPosition(isEnable: false);
    });
  }

  @override
  void initState() {
    super.initState();
    _tspMapController = getIt.get();
    apiKey = dotenv.env[Constant.vietmapAccessToken];
    _initialCamPos = CameraPosition(
      target: _mapBloc.state.currentLocation ?? LocationManager.currentLocation!,
      zoom: Constant.defaultMapZoomValue,
    );
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String mapStyleString =
        AppTheme.isDarkMode(context)
            ? "${Constant.darkTileMapUrl}$apiKey"
            : "${Constant.defaultTileMapUrl}$apiKey";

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
      child: BlocBuilder<MapBloc, MapState>(
        bloc: _mapBloc,
        buildWhen:
            (previous, current) =>
                previous.trackCameraPosition != current.trackCameraPosition,
        builder: (context, state) {
          return VietmapGL(
            rotateGesturesEnabled: true,
            trackCameraPosition: state.trackCameraPosition,
            logoEnabled: false,
            compassEnabled: false,
            myLocationTrackingMode: MyLocationTrackingMode.none,
            onMapClick: _onMapClicked,
            onStyleLoadedCallback: _onLoadedCallback,
            onCameraIdle: _scheduleDisableTracking,
            minMaxZoomPreference: const MinMaxZoomPreference(10, 20),
            styleString: mapStyleString,
            initialCameraPosition: _initialCamPos,
            onMapCreated: _onMapCreated,
          );
        },
      ),
    );
  }

  void _onMapCreated(VietmapController controller) async {
    AppLogger().log("Map created");
    _tspMapController.setMapController(controller);

    // refactor
    _mapBloc.setMapCtrl(controller);
    _mapBloc.setCurrentLocation();
  }

  void _onMapClicked(Point<double> point, LatLng coordinates) async {
    if (kDebugMode) {
      _deliveryBloc.confirmArrived(coordinates);
    }
  }

  void _onLoadedCallback() async {
    await _tspMapController.mapController!.setSymbolIconAllowOverlap(true);
    await _tspMapController.mapController!.setSymbolTextAllowOverlap(true);

    await _mapBloc.state.mapCtrl!.setSymbolIconAllowOverlap(true);
    await _mapBloc.state.mapCtrl!.setSymbolTextAllowOverlap(true);
  }
}

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final DeliveryBloc _deliveryBloc = getIt.get();
  final HomeBloc _homeBloc = getIt.get();

  late TspMapController _tspMapController;
  late CameraPosition _initialCamPos;
  String? apiKey;
  int _lastUpdate = 0;
  StreamSubscription? _compassSub;

  @override
  void initState() {
    super.initState();
    _tspMapController = getIt.get();
    apiKey = dotenv.env[Constant.vietmapAccessToken];
    _initialCamPos = CameraPosition(
      target: _homeBloc.currentLocation!,
      zoom: Constant.defaultMapZoomValue,
    );

    _compassSub = FlutterCompass.events?.listen(_onListenCompass);
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }

  void _onListenCompass(CompassEvent event) {
    final heading = event.heading;
    final lastHeading = _homeBloc.lastHeading;
    if (heading == null ||
        _tspMapController.mapController == null ||
        !_homeBloc.isSocketConnected) {
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastUpdate < 500) return;
    _lastUpdate = now;

    if (lastHeading == 0.0 || (heading - lastHeading).abs() > 2) {
      _homeBloc.updateHeading(heading);
    }
  }

  @override
  Widget build(BuildContext context) {
    String mapStyleString =
        AppTheme.isDarkMode(context)
            ? "${Constant.darkTileMapUrl}$apiKey"
            : "${Constant.defaultTileMapUrl}$apiKey";

    return VietmapGL(
      rotateGesturesEnabled: true,
      trackCameraPosition: true,
      logoEnabled: false,
      compassEnabled: false,
      myLocationTrackingMode: MyLocationTrackingMode.trackingCompass,
      onMapClick: _onMapClicked,
      onStyleLoadedCallback: _onLoadedCallback,
      minMaxZoomPreference: const MinMaxZoomPreference(10, 20),
      styleString: mapStyleString,
      initialCameraPosition: _initialCamPos,
      onMapCreated: _onMapCreated,
    );
  }

  void _onMapCreated(VietmapController controller) async {
    _tspMapController.setMapController(controller);
  }

  void _onMapClicked(Point<double> point, LatLng coordinates) async {
    if (kDebugMode) {
      _deliveryBloc.confirmArrived(coordinates);
    }
  }

  void _onLoadedCallback() async {
    await _tspMapController.mapController!.setSymbolIconAllowOverlap(true);
    await _tspMapController.mapController!.setSymbolTextAllowOverlap(true);
  }
}

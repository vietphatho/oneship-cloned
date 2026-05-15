import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'map_state.freezed.dart';

@freezed
abstract class MapState with _$MapState {
  const factory MapState({
    VietmapController? mapCtrl,
    @Default(MapActionType.none) MapActionType mapAction,
    @Default(true) bool trackCameraPosition,
    List<LatLng>? currentRoute,
    StreamSubscription? compassSub,
    @Default(0.0) double heading,
    LatLng? currentLocation,
  }) = _MapState;
}

enum MapActionType { none, focusMyLocation }

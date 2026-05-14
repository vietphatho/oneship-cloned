import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'map_state.freezed.dart';

@freezed
abstract class MapState with _$MapState {
  const factory MapState({
    VietmapController? mapCtrl,
    @Default(MapActionType.none) MapActionType mapAction,
    @Default(true) bool trackCameraPosition,
    List<LatLng>? currentRoute,
  }) = _MapState;
}

extension MapStateX on MapState {
  LatLng? get currentLocation => LocationManager.currentLocation;
}

enum MapActionType { none, focusMyLocation }

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'map_state.freezed.dart';

@freezed
abstract class MapState with _$MapState {
  const factory MapState({
    @Default("") String mapStyleAssets,
    VietmapController? mapCtrl,
    @Default(MapActionType.none) MapActionType mapAction,
    @Default(true) bool trackCameraPosition,
    @Default(false) bool isFollowingPointer,
    @Default(0.0) double curHeading,
    LatLng? curLocation,
  }) = _MapState;
}

enum MapActionType { none, focusMyLocation }

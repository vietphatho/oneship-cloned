import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'base_coordinates.freezed.dart';
part 'base_coordinates.g.dart';

@freezed
abstract class BaseCoordinates with _$BaseCoordinates {
  const factory BaseCoordinates({
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "coordinates") @Default([]) List<double> coordinates,
  }) = _BaseCoordinates;

  factory BaseCoordinates.fromJson(Map<String, dynamic> json) =>
      _$BaseCoordinatesFromJson(json);
}

extension BaseCoordinatesExt on BaseCoordinates {
  LatLng? get latLng {
    if (coordinates.length == 2) {
      return LatLng(coordinates.lastOrNull ?? 0, coordinates.firstOrNull ?? 0);
    }
    return null;
  }
}

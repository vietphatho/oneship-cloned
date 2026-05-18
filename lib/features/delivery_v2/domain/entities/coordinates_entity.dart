import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'coordinates_entity.freezed.dart';
part 'coordinates_entity.g.dart';

@freezed
abstract class CoordinatesEntity with _$CoordinatesEntity {
  const factory CoordinatesEntity({
    @JsonKey(name: "latitude") double? latitude,
    @JsonKey(name: "longitude") double? longitude,
  }) = _CoordinatesEntity;

  factory CoordinatesEntity.fromJson(Map<String, dynamic> json) =>
      _$CoordinatesEntityFromJson(json);

  Map<String, dynamic> toJson();

  factory CoordinatesEntity.fromLatLng(LatLng latLng) =>
      CoordinatesEntity(latitude: latLng.latitude, longitude: latLng.longitude);

  factory CoordinatesEntity.fromBase(BaseCoordinates coor) => CoordinatesEntity(
    latitude: coor.coordinates.lastOrNull,
    longitude: coor.coordinates.firstOrNull,
  );
}

extension CoordinatesEntityX on CoordinatesEntity {
  LatLng get latLng => LatLng(latitude ?? 0, longitude ?? 0);
}

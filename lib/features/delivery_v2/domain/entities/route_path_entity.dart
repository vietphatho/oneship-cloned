import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/route_path.dart';

part 'route_path_entity.freezed.dart';
part 'route_path_entity.g.dart';

@freezed
abstract class RoutePathEntity with _$RoutePathEntity {
  const factory RoutePathEntity({
    @Default(0) double distance,
    @Default(0) double weight,
    @Default(0) int time,
    @Default(0) int transfer,
    @Default(false) bool pointsEncoded,
    @Default([]) List<double> bbox,
    PointsEntity? snappedWaypoint,
    PointsEntity? points,
    List<int>? pointsOrder,
  }) = _RoutePathEntity;

  factory RoutePathEntity.fromJson(Map<String, dynamic> json) =>
      _$RoutePathEntityFromJson(json);

  Map<String, dynamic> toJson();

  factory RoutePathEntity.fromDto(RoutePath dto) {
    return RoutePathEntity(
      distance: dto.distance,
      weight: dto.weight,
      time: dto.time,
      transfer: dto.transfer,
      pointsEncoded: dto.pointsEncoded,
      bbox: dto.bbox,
      snappedWaypoint:
          dto.snappedWaypoint != null
              ? PointsEntity.fromDto(dto.snappedWaypoint!)
              : null,
      points: dto.points != null ? PointsEntity.fromDto(dto.points!) : null,
      pointsOrder: dto.pointsOrder,
    );
  }
}

@freezed
abstract class PointsEntity with _$PointsEntity {
  const factory PointsEntity({
    String? type,
    @Default([]) List<List<double>> coordinates,
  }) = _PointsEntity;

  factory PointsEntity.fromJson(Map<String, dynamic> json) =>
      _$PointsEntityFromJson(json);

  Map<String, dynamic> toJson();

  factory PointsEntity.fromDto(Points dto) {
    return PointsEntity(type: dto.type, coordinates: dto.coordinates);
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'route_path.freezed.dart';
part 'route_path.g.dart';

@freezed
abstract class RoutePath with _$RoutePath {
  const factory RoutePath({
    @JsonKey(name: "distance") @Default(0) double distance,
    @JsonKey(name: "weight") @Default(0) double weight,
    @JsonKey(name: "time") @Default(0) int time,
    @JsonKey(name: "transfer") @Default(0) int transfer,
    @JsonKey(name: "points_encoded") @Default(false) bool pointsEncoded,
    @JsonKey(name: "bbox") @Default([]) List<double> bbox,
    @JsonKey(name: "snapped_waypoints") Points? snappedWaypoint,
    @JsonKey(name: "points") Points? points,
    @JsonKey(name: "instructions") @Default([]) List<Instruction> instructions,
    @JsonKey(name: "points_order") List<int>? pointsOrder,
  }) = _RoutePath;

  factory RoutePath.fromJson(Map<String, dynamic> json) =>
      _$RoutePathFromJson(json);
}

@freezed
abstract class Instruction with _$Instruction {
  const factory Instruction({
    @JsonKey(name: "distance") @Default(0) double distance,
    @JsonKey(name: "heading") @Default(0) int heading,
    @JsonKey(name: "sign") @Default(0) int sign,
    @JsonKey(name: "interval") @Default([]) List<int> interval,
    @JsonKey(name: "text") String? text,
    @JsonKey(name: "time") @Default(0) int time,
    @JsonKey(name: "street_name") String? streetName,
    @JsonKey(name: "last_heading") @Default(0) double lastHeading,
  }) = _Instruction;

  factory Instruction.fromJson(Map<String, dynamic> json) =>
      _$InstructionFromJson(json);
}

@freezed
abstract class Points with _$Points {
  const factory Points({
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "coordinates") @Default([]) List<List<double>> coordinates,
  }) = _Points;

  factory Points.fromJson(Map<String, dynamic> json) => _$PointsFromJson(json);
}

extension PointsExt on Points {
  List<LatLng> get coordinatesInLatLong =>
      coordinates
          .map((e) => LatLng(e.lastOrNull ?? 0, e.firstOrNull ?? 0))
          .toList();
}

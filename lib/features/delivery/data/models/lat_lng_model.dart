import 'package:freezed_annotation/freezed_annotation.dart';

part 'lat_lng_model.freezed.dart';
part 'lat_lng_model.g.dart';

@freezed
abstract class LatLngModel with _$LatLngModel {
  const factory LatLngModel({double? latitude, double? longitude}) =
      _LatLngModel;

  factory LatLngModel.fromJson(Map<String, dynamic> json) =>
      _$LatLngModelFromJson(json);
}

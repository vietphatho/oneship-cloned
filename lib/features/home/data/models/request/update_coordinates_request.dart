import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/features/home/data/models/request/update_availability_status_request.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'update_coordinates_request.freezed.dart';
part 'update_coordinates_request.g.dart';

@freezed
abstract class UpdateCoordinatesRequest with _$UpdateCoordinatesRequest {
  const factory UpdateCoordinatesRequest({
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "data") Coordinates? data,
  }) = _UpdateCoordinatesRequest;

  factory UpdateCoordinatesRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateCoordinatesRequestFromJson(json);

  factory UpdateCoordinatesRequest.create(LatLng coordinates) =>
      UpdateCoordinatesRequest(
        type: OwnerType.SHIPPER,
        data: Coordinates(
          latitude: coordinates.latitude,
          longitude: coordinates.longitude,
        ),
      );
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'update_availability_status_request.freezed.dart';
part 'update_availability_status_request.g.dart';

@freezed
abstract class UpdateAvailabilityStatusRequest
    with _$UpdateAvailabilityStatusRequest {
  const factory UpdateAvailabilityStatusRequest({
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "data") AvailabilityStatusData? data,
  }) = _UpdateAvailabilityStatusRequest;

  factory UpdateAvailabilityStatusRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateAvailabilityStatusRequestFromJson(json);

  factory UpdateAvailabilityStatusRequest.create({
    required bool status,
    required LatLng? coordinates,
  }) => UpdateAvailabilityStatusRequest(
    type: OwnerType.SHIPPER,
    data: AvailabilityStatusData(
      status:
          status
              ? AvailabilityStatus.online.name
              : AvailabilityStatus.offline.name,
      payload: Coordinates(
        latitude: coordinates?.latitude,
        longitude: coordinates?.longitude,
      ),
    ),
  );
}

@freezed
abstract class AvailabilityStatusData with _$AvailabilityStatusData {
  const factory AvailabilityStatusData({
    @JsonKey(name: "status") String? status,
    @JsonKey(name: "payload") Coordinates? payload,
  }) = _AvailabilityStatusData;

  factory AvailabilityStatusData.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityStatusDataFromJson(json);
}

@freezed
abstract class Coordinates with _$Coordinates {
  const factory Coordinates({
    @JsonKey(name: "longitude") double? longitude,
    @JsonKey(name: "latitude") double? latitude,
  }) = _Coordinates;

  factory Coordinates.fromJson(Map<String, dynamic> json) =>
      _$CoordinatesFromJson(json);
}

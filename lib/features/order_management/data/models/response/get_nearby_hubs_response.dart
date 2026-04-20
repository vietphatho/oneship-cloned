import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';

part 'get_nearby_hubs_response.freezed.dart';
part 'get_nearby_hubs_response.g.dart';

@freezed
abstract class GetNearbyHubsResponse with _$GetNearbyHubsResponse {
  const factory GetNearbyHubsResponse({
    @JsonKey(name: "data") List<NearbyHub>? data,
    @JsonKey(name: "total") int? total,
  }) = _GetNearbyHubsResponse;

  factory GetNearbyHubsResponse.fromJson(Map<String, dynamic> json) =>
      _$GetNearbyHubsResponseFromJson(json);
}

@freezed
abstract class NearbyHub with _$NearbyHub {
  const factory NearbyHub({
    @JsonKey(name: "shopId") String? shopId,
    @JsonKey(name: "shopName") String? shopName,
    @JsonKey(name: "fullAddress") String? address,
    @JsonKey(name: "phone") String? phone,
    @JsonKey(name: "coordinates") BaseCoordinates? coordinates,
    @JsonKey(name: "distance") double? distance,
  }) = _NearbyHub;

  factory NearbyHub.fromJson(Map<String, dynamic> json) =>
      _$NearbyHubFromJson(json);
}

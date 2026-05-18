import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'get_routing_request.freezed.dart';
part 'get_routing_request.g.dart';

@freezed
abstract class GetRoutingRequest with _$GetRoutingRequest {
  const factory GetRoutingRequest({
    @JsonKey(name: "points") List<List<double>>? points,
  }) = _GetRoutingRequest;

  factory GetRoutingRequest.fromJson(Map<String, dynamic> json) =>
      _$GetRoutingRequestFromJson(json);

  Map<String, dynamic> toJson();

  factory GetRoutingRequest.fromCoordinates({
    required CoordinatesEntity origin,
    required CoordinatesEntity destination,
  }) =>
      GetRoutingRequest(
        points: [
          [origin.longitude ?? 0.0, origin.latitude ?? 0.0],
          [destination.longitude ?? 0.0, destination.latitude ?? 0.0],
        ],
      );

  factory GetRoutingRequest.fromCoor({
    required LatLng curCoor,
    required LatLng desCoor,
  }) =>
      GetRoutingRequest(
        points: [
          [curCoor.longitude, curCoor.latitude],
          [desCoor.longitude, desCoor.latitude],
        ],
      );
}

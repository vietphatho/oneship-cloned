import 'package:freezed_annotation/freezed_annotation.dart';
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

  factory GetRoutingRequest.fromCoor({
    required LatLng curCoor,
    required LatLng desCoor,
  }) => GetRoutingRequest(
    points: [
      [curCoor.latitude, curCoor.longitude],
      [desCoor.latitude, desCoor.longitude],
    ],
  );
}

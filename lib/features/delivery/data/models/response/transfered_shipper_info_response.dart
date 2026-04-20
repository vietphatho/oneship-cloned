import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'transfered_shipper_info_response.freezed.dart';
part 'transfered_shipper_info_response.g.dart';

@freezed
abstract class TransferedShipperInfoResponse
    with _$TransferedShipperInfoResponse {
  const factory TransferedShipperInfoResponse({
    @JsonKey(name: "state") String? state,
    @JsonKey(name: "data") TransferedShipperInfo? data,
  }) = _TransferedShipperInfoResponse;

  factory TransferedShipperInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$TransferedShipperInfoResponseFromJson(json);
}

@freezed
abstract class TransferedShipperInfo with _$TransferedShipperInfo {
  const factory TransferedShipperInfo({
    @JsonKey(name: "transferId") String? transferId,
    @JsonKey(name: "displayName") String? displayName,
    @JsonKey(name: "phone") String? phone,
    @JsonKey(name: "coordinates") @Default([]) List<double> coordinates,
  }) = _TransferedShipperInfo;

  factory TransferedShipperInfo.fromJson(Map<String, dynamic> json) =>
      _$TransferedShipperInfoFromJson(json);
}

extension TransferedShipperInfoExt on TransferedShipperInfo {
  LatLng? get latLng {
    if (coordinates.length == 2) {
      return LatLng(coordinates.lastOrNull ?? 0, coordinates.firstOrNull ?? 0);
    }
    return null;
  }
}

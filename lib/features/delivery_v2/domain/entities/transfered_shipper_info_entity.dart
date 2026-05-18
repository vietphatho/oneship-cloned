import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/transfered_shipper_info_response.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'transfered_shipper_info_entity.freezed.dart';

@freezed
abstract class TransferedShipperInfoEntity with _$TransferedShipperInfoEntity {
  const TransferedShipperInfoEntity._();

  const factory TransferedShipperInfoEntity({
    String? state,
    @Default("") String transferId,
    @Default("") String displayName,
    @Default("") String phone,
    @Default(LatLng(0, 0)) LatLng coordinates,
  }) = _TransferedShipperInfoEntity;

  LatLng? get latLng => coordinates;

  factory TransferedShipperInfoEntity.from(TransferedShipperInfoResponse dto) {
    return TransferedShipperInfoEntity(
      state: dto.state,
      transferId: dto.data?.transferId ?? "",
      displayName: dto.data?.displayName ?? "",
      phone: dto.data?.phone ?? "",
      coordinates: LatLng(
        dto.data?.coordinates.lastOrNull ?? 0,
        dto.data?.coordinates.firstOrNull ?? 0,
      ),
    );
  }
}

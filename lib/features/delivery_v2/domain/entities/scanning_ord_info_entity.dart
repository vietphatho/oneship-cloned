import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/get_scanning_odr_info_response.dart';

part 'scanning_ord_info_entity.freezed.dart';
part 'scanning_ord_info_entity.g.dart';

@freezed
abstract class ScanningOrdInfoEntity with _$ScanningOrdInfoEntity {
  const ScanningOrdInfoEntity._();

  const factory ScanningOrdInfoEntity({
    int? sequenceInRoute,
    int? dailySequence,
    @Default("") String trackingCode,
    @Default("") String orderId,
    @Default(false) bool scanned,
    DateTime? scannedAt,
    @Default(true) bool isPickable,
  }) = _ScanningOrdInfoEntity;

  factory ScanningOrdInfoEntity.fromJson(Map<String, dynamic> json) =>
      _$ScanningOrdInfoEntityFromJson(json);

  Map<String, dynamic> toJson();

  factory ScanningOrdInfoEntity.from(ScanningOrdInfo dto) {
    return ScanningOrdInfoEntity(
      sequenceInRoute: dto.sequenceInRoute,
      dailySequence: dto.dailySequence,
      trackingCode: dto.trackingCode ?? "",
      orderId: dto.orderId ?? "",
      scanned: dto.scanned ?? false,
      scannedAt: dto.scannedAt,
      isPickable: dto.isPickable,
    );
  }
}

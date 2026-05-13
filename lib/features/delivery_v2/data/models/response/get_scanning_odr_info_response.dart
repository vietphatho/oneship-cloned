import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_scanning_odr_info_response.freezed.dart';
part 'get_scanning_odr_info_response.g.dart';

@freezed
abstract class GetScanningOdrInfoResponse with _$GetScanningOdrInfoResponse {
  const factory GetScanningOdrInfoResponse({
    @JsonKey(name: "orders") List<ScanningOrdInfo>? orders,
  }) = _GetScanningOdrInfoResponse;

  factory GetScanningOdrInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$GetScanningOdrInfoResponseFromJson(json);
}

@freezed
abstract class ScanningOrdInfo with _$ScanningOrdInfo {
  const factory ScanningOrdInfo({
    @JsonKey(name: "sequenceInRoute") int? sequenceInRoute,
    @JsonKey(name: "dailySequence") int? dailySequence,
    @JsonKey(name: "trackingCode") String? trackingCode,
    @JsonKey(name: "orderId") String? orderId,
    @JsonKey(name: "scanned") bool? scanned,
    @JsonKey(name: "scannedAt") DateTime? scannedAt,
    @Default(true) bool isPickable,
  }) = _ScanningOrdInfo;

  factory ScanningOrdInfo.fromJson(Map<String, dynamic> json) =>
      _$ScanningOrdInfoFromJson(json);
}

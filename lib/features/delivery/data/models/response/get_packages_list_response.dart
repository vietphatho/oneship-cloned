import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_packages_list_response.freezed.dart';
part 'get_packages_list_response.g.dart';

@freezed
abstract class GetPackagesListResponse with _$GetPackagesListResponse {
  const factory GetPackagesListResponse({
    @JsonKey(name: "orders") List<OrderPackage>? orders,
  }) = _GetPackagesListResponse;

  factory GetPackagesListResponse.fromJson(Map<String, dynamic> json) =>
      _$GetPackagesListResponseFromJson(json);
}

@freezed
abstract class OrderPackage with _$OrderPackage {
  const factory OrderPackage({
    @JsonKey(name: "sequenceInRoute") int? sequenceInRoute,
    @JsonKey(name: "dailySequence") int? dailySequence,
    @JsonKey(name: "trackingCode") String? trackingCode,
    @JsonKey(name: "orderId") String? orderId,
    @JsonKey(name: "scanned") bool? scanned,
    @JsonKey(name: "scannedAt") DateTime? scannedAt,
    @Default(true) bool isPickable,
  }) = _OrderPackage;

  factory OrderPackage.fromJson(Map<String, dynamic> json) =>
      _$OrderPackageFromJson(json);
}

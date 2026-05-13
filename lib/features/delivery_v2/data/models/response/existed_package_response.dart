import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/package.dart';

part 'existed_package_response.freezed.dart';
part 'existed_package_response.g.dart';

@freezed
abstract class ExistedPackageResponse with _$ExistedPackageResponse {
  const factory ExistedPackageResponse({
    String? state,
    @Default([]) List<Package> data,
    int? closestWaypointIndex,
    int? mergeLimitSequence,
  }) = _ExistedPackageResponse;

  factory ExistedPackageResponse.fromJson(Map<String, dynamic> json) =>
      _$ExistedPackageResponseFromJson(json);
}

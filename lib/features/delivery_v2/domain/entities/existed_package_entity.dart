import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/package_entity.dart';

part 'existed_package_entity.freezed.dart';
part 'existed_package_entity.g.dart';

@freezed
abstract class ExistedPackageEntity with _$ExistedPackageEntity {
  const factory ExistedPackageEntity({
    String? state,

    @Default([]) List<PackageEntity> data,

    int? closestWaypointIndex,

    @Default(0) int mergeLimitSequence,
  }) = _ExistedPackageEntity;

  factory ExistedPackageEntity.fromJson(Map<String, dynamic> json) =>
      _$ExistedPackageEntityFromJson(json);

  Map<String, dynamic> toJson();

  factory ExistedPackageEntity.fromDto(ExistedPackageResponse dto) {
    return ExistedPackageEntity(
      state: dto.state,

      data: dto.data.map((e) => PackageEntity.from(e)).toList(),

      closestWaypointIndex: dto.closestWaypointIndex,

      mergeLimitSequence: dto.mergeLimitSequence ?? 0,
    );
  }
}

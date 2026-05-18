import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/shop_detail.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/shop_detail_entity.dart';

part 'assigned_package_entity.freezed.dart';
part 'assigned_package_entity.g.dart';

@freezed
abstract class AssignedPackageEntity with _$AssignedPackageEntity {
  const factory AssignedPackageEntity({
    @Default("") String? id,
    String? shipperId,
    String? type,

    ShopDetailEntity? shop,

    @Default(0) int orderCount,

    @Default(0) int distance,
    @Default(0) int duration,

    int? batchIndex,

    String? parentPackageId,

    String? timestamp,

    @Default(0) int timeoutSeconds,

    String? shopAddress,
    String? firstOrderAddress,
    String? lastOrderAddress,

    @Default(0) int cod,

    @Default(0) int totalDeliveryFee,

    @Default(0) int shippingFee,

    @Default(false) bool isMandatory,

    String? message,
  }) = _AssignedPackageEntity;

  factory AssignedPackageEntity.fromJson(Map<String, dynamic> json) =>
      _$AssignedPackageEntityFromJson(json);

  @override
  Map<String, dynamic> toJson();

  factory AssignedPackageEntity.fromDto(AssignedPackage dto) {
    return AssignedPackageEntity(
      id: dto.id,
      shipperId: dto.shipperId,
      type: dto.type,

      shop:
          dto.shop != null
              ? ShopDetailEntity.fromDto(dto.shop! as ShopDetail)
              : null,

      orderCount: dto.orderCount ?? 0,

      distance: dto.distance,
      duration: dto.duration,

      batchIndex: dto.batchIndex,

      parentPackageId: dto.parentPackageId.toString(),

      timestamp: dto.timestamp,

      timeoutSeconds: dto.timeoutSeconds,

      shopAddress: dto.shopAddress,
      firstOrderAddress: dto.firstOrderAddress,
      lastOrderAddress: dto.lastOrderAddress,

      cod: dto.cod,

      totalDeliveryFee: dto.totalDeliveryFee,

      shippingFee: dto.shippingFee,

      isMandatory: dto.isMandatory,

      message: dto.message,
    );
  }
}

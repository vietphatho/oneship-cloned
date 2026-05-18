import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/shop_detail.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';

part 'shop_detail_entity.freezed.dart';
part 'shop_detail_entity.g.dart';

@freezed
abstract class ShopDetailEntity with _$ShopDetailEntity {
  const factory ShopDetailEntity({
    String? id,
    String? shopName,
    String? fullAddress,
    String? phone,
    CoordinatesEntity? coordinates,
  }) = _ShopDetailEntity;

  factory ShopDetailEntity.fromJson(Map<String, dynamic> json) =>
      _$ShopDetailEntityFromJson(json);

  Map<String, dynamic> toJson();

  factory ShopDetailEntity.fromDto(ShopDetail dto) {
    return ShopDetailEntity(
      id: dto.id,
      shopName: dto.shopName,
      fullAddress: dto.fullAddress,
      phone: dto.phone,
      coordinates:
          dto.coordinates != null
              ? CoordinatesEntity.fromBase(dto.coordinates!)
              : null,
    );
  }
}

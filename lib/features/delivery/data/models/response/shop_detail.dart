import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';

part 'shop_detail.freezed.dart';
part 'shop_detail.g.dart';

@freezed
abstract class ShopDetail with _$ShopDetail {
  const factory ShopDetail({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "shopName") String? shopName,
    @JsonKey(name: "fullAddress") String? fullAddress,
    @JsonKey(name: "phone") String? phone,
    @JsonKey(name: "coordinates") BaseCoordinates? coordinates,
  }) = _ShopDetail;

  factory ShopDetail.fromJson(Map<String, dynamic> json) =>
      _$ShopDetailFromJson(json);
}

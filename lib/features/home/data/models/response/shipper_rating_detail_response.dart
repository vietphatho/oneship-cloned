import 'package:freezed_annotation/freezed_annotation.dart';

part 'shipper_rating_detail_response.freezed.dart';
part 'shipper_rating_detail_response.g.dart';

@freezed
abstract class ShipperRatingDetailResponse with _$ShipperRatingDetailResponse {
  const factory ShipperRatingDetailResponse({
    @JsonKey(name: "reviewedId") String? reviewedId,
    @JsonKey(name: "totalRatings") int? totalRatings,
    @JsonKey(name: "star5Count") int? star5Count,
    @JsonKey(name: "star4Count") int? star4Count,
    @JsonKey(name: "star3Count") int? star3Count,
    @JsonKey(name: "star2Count") int? star2Count,
    @JsonKey(name: "star1Count") int? star1Count,
    @JsonKey(name: "avgRating") double? avgRating,
    @JsonKey(name: "updatedAt") DateTime? updatedAt,
  }) = _ShipperRatingDetailResponse;

  factory ShipperRatingDetailResponse.fromJson(Map<String, dynamic> json) =>
      _$ShipperRatingDetailResponseFromJson(json);
}

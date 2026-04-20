import 'package:freezed_annotation/freezed_annotation.dart';

part 'model_province.freezed.dart';
part 'model_province.g.dart';

@freezed
abstract class ProvinceData with _$ProvinceData {
  const factory ProvinceData({
    String? name,
    int? code,
    String? divisionType,
    String? codename,
    int? phoneCode,
    List<dynamic>? wards,
  }) = _ProvinceData;

  factory ProvinceData.fromJson(Map<String, dynamic> json) =>
      _$ProvinceDataFromJson(json);
}

@freezed
abstract class WardData with _$WardData {
  const factory WardData({
    String? name,
    int? code,
    String? divisionType,
    String? codename,
    @JsonKey(name: "province_code") int? provinceCode,
  }) = _WardData;

  factory WardData.fromJson(Map<String, dynamic> json) => _$WardDataFromJson(json);
}

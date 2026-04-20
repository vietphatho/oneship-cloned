import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_system_config_response.freezed.dart';
part 'get_system_config_response.g.dart';

@freezed
abstract class GetSystemConfigResponse with _$GetSystemConfigResponse {
  const factory GetSystemConfigResponse({
    @JsonKey(name: "companyName") @Default("unknown") String companyName,
    @JsonKey(name: "companyDescription") @Default("") String companyDescription,
    @JsonKey(name: "companyLogo") @Default("") String companyLogo,
    @JsonKey(name: "companyHotline") @Default("") String companyHotline,
    @JsonKey(name: "companyEmail") @Default("") String companyEmail,
  }) = _GetSystemConfigResponse;

  factory GetSystemConfigResponse.fromJson(Map<String, dynamic> json) =>
      _$GetSystemConfigResponseFromJson(json);
}

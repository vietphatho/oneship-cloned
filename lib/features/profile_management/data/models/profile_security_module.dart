import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_security_module.freezed.dart';
part 'profile_security_module.g.dart';

@freezed
abstract class ProfileSecurityModule with _$ProfileSecurityModule {
  const factory ProfileSecurityModule({
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "title_key") String? titleKey,
    @JsonKey(name: "data") List<ProfileSecuritySubModule>? data,
  }) = _ProfileSecurityModule;

  factory ProfileSecurityModule.fromJson(Map<String, dynamic> json) =>
      _$ProfileSecurityModuleFromJson(json);
}

@freezed
abstract class ProfileSecuritySubModule with _$ProfileSecuritySubModule {
  const factory ProfileSecuritySubModule({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "title_key") String? titleKey,
    @JsonKey(name: "description_key") String? descriptionKey,
  }) = _ProfileSecuritySubModule;

  factory ProfileSecuritySubModule.fromJson(Map<String, dynamic> json) =>
      _$ProfileSecuritySubModuleFromJson(json);
}

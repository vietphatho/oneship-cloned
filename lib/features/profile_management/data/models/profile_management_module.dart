import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_management_module.freezed.dart';
part 'profile_management_module.g.dart';

@freezed
abstract class ProfileManagementModule with _$ProfileManagementModule {
  const factory ProfileManagementModule({
    @JsonKey(name: "title") String? title,
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "sub_modules") List<ProfileManagementSubModule>? subModules,
  }) = _ProfileManagementModule;

  factory ProfileManagementModule.fromJson(Map<String, dynamic> json) =>
      _$ProfileManagementModuleFromJson(json);
}

@freezed
abstract class ProfileManagementSubModule with _$ProfileManagementSubModule {
  const factory ProfileManagementSubModule({
    @JsonKey(name: "title") String? title,
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "is_completed") bool? isCompleted,
  }) = _ProfileManagementSubModule;

  factory ProfileManagementSubModule.fromJson(Map<String, dynamic> json) =>
      _$ProfileManagementSubModuleFromJson(json);
}

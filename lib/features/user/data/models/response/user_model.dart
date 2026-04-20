import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
abstract class UserModel with _$UserModel {
  const factory UserModel({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "userLogin") String? userLogin,
    @JsonKey(name: "userNicename") String? userNicename,
    @JsonKey(name: "userEmail") String? userEmail,
    @JsonKey(name: "userStatus") String? userStatus,
    @JsonKey(name: "userPhone") String? userPhone,
    @JsonKey(name: "userCode") String? userCode,
    @JsonKey(name: "avatarUrl") String? avatarUrl,
    @JsonKey(name: "userRegistered") dynamic userRegistered,
    @JsonKey(name: "coordinates") BaseCoordinates? coordinates,
    @JsonKey(name: "roleId") int? roleId,
    @JsonKey(name: "hasSecondPassword") bool? hasSecondPassword,
    @JsonKey(name: "isVerified") bool? isVerified,
    @JsonKey(name: "role") UserRole? role,
    @JsonKey(name: "profile") AddressInfo? profile,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

@freezed
abstract class AddressInfo with _$AddressInfo {
  const factory AddressInfo({
    @JsonKey(name: "fullAddress") String? fullAddress,
    @JsonKey(name: "provinceCode") int? provinceCode,
    @JsonKey(name: "wardCode") int? wardCode,
    @JsonKey(name: "provinceName") String? provinceName,
    @JsonKey(name: "wardName") String? wardName,
    @JsonKey(name: "shipperClass") String? shipperClass,
  }) = _AddressInfo;

  factory AddressInfo.fromJson(Map<String, dynamic> json) =>
      _$AddressInfoFromJson(json);
}

@freezed
abstract class UserRole with _$UserRole {
  const factory UserRole({
    @JsonKey(name: "id") int? id,
    @JsonKey(name: "roleName") String? roleName,
    @JsonKey(name: "roleDisplayName") String? roleDisplayName,
  }) = _UserRole;

  factory UserRole.fromJson(Map<String, dynamic> json) =>
      _$UserRoleFromJson(json);
}

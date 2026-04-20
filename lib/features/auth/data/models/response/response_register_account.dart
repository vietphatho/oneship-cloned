// To parse this JSON data, do
//
//     final registerAccountResult = registerAccountResultFromJson(jsonString);

import 'package:freezed_annotation/freezed_annotation.dart';

part 'response_register_account.freezed.dart';
part 'response_register_account.g.dart';

@freezed
abstract class UserData with _$UserData {
  const factory UserData({
    String? id,
    String? userLogin,
    String? userNicename,
    String? userEmail,
    String? userStatus,
    String? userPhone,
    String? updatedAt,
    dynamic lastCoordinatesUpdated,
    String? userRegistered,
    int? failedLoginAttempts,
    dynamic lockoutUntil,
    dynamic lastLoginAt,
    dynamic coordinates,
    int? roleId,
    Role? role,
    dynamic previousCoordinates,
  }) = _UserData;

  factory UserData.fromJson(Map<String, dynamic> json) => _$UserDataFromJson(json);
}

@freezed
abstract class Role with _$Role {
  const factory Role({
    int? id,
    String? roleName,
    String? roleDisplayName,
    String? roleDescription,
    List<String>? permissions,
    String? createdAt,
    String? updatedAt,
  }) = _Role;

  factory Role.fromJson(Map<String, dynamic> json) => _$RoleFromJson(json);
}

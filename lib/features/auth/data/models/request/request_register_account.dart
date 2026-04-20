import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_register_account.freezed.dart';
part 'request_register_account.g.dart';

@freezed
abstract class RequestRegisterAccount with _$RequestRegisterAccount {
  const factory RequestRegisterAccount({
    @JsonKey(name: "userLogin") String? userLogin,
    @JsonKey(name: "userPass") String? userPass,
    @JsonKey(name: "displayName") String? displayName,
    @JsonKey(name: "userEmail") String? userEmail,
    @JsonKey(name: "userPhone") String? userPhone,
    @JsonKey(name: "otp") String? otp,
    @JsonKey(name: "roleName") String? roleName,
    @JsonKey(name: "avatarUrl") String? avatarUrl,
    @JsonKey(name: "fullAddress") String? fullAddress,
    @JsonKey(name: "provinceCode") int? provinceCode,
    @JsonKey(name: "wardCode") int? wardCode,
    @JsonKey(name: "provinceName") String? provinceName,
    @JsonKey(name: "wardName") String? wardName,
  }) = _RequestRegisterAccount;

  factory RequestRegisterAccount.fromJson(Map<String, dynamic> json) =>
      _$RequestRegisterAccountFromJson(json);
}

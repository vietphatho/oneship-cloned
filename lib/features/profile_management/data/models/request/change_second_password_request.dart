import 'package:freezed_annotation/freezed_annotation.dart';

part 'change_second_password_request.freezed.dart';
part 'change_second_password_request.g.dart';

@freezed
abstract class ChangeSecondPasswordRequest with _$ChangeSecondPasswordRequest {
  const factory ChangeSecondPasswordRequest({
    @JsonKey(name: "phone") String? phone,
    @JsonKey(name: "otp") String? otp,
    @JsonKey(name: "currentPassword") String? currentPassword,
    @JsonKey(name: "currentSecondPassword") String? currentSecondPassword,
    @JsonKey(name: "newSecondPassword") String? newSecondPassword,
  }) = _ChangeSecondPasswordRequest;

  factory ChangeSecondPasswordRequest.fromJson(Map<String, dynamic> json) =>
      _$ChangeSecondPasswordRequestFromJson(json);
}

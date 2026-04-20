import 'package:freezed_annotation/freezed_annotation.dart';
part 'request_reset_password.freezed.dart';
part 'request_reset_password.g.dart';

@freezed
abstract class RequestResetPassword with _$RequestResetPassword {
  const factory RequestResetPassword({
    required String phone,
    required String otp,
    required String newPassword,
  }) = _RequestResetPassword;

  factory RequestResetPassword.fromJson(Map<String, dynamic> json) =>
      _$RequestResetPasswordFromJson(json);
}

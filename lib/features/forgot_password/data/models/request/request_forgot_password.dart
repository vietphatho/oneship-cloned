import 'package:freezed_annotation/freezed_annotation.dart';
part 'request_forgot_password.freezed.dart';
part 'request_forgot_password.g.dart';

@freezed
abstract class RequestForgotPassword with _$RequestForgotPassword {
  const factory RequestForgotPassword({
    String? phone,
    String? otp,
    String? newPassword,
  }) = _RequestForgotPassword;

  factory RequestForgotPassword.fromJson(Map<String, dynamic> json) =>
      _$RequestForgotPasswordFromJson(json);
}

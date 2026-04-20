import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_verify_otp.freezed.dart';
part 'request_verify_otp.g.dart';

@freezed
abstract class RequestVerifyOtp with _$RequestVerifyOtp {
  const factory RequestVerifyOtp({required String phone, required String otp}) =
      _RequestVerifyOtp;

  factory RequestVerifyOtp.fromJson(Map<String, dynamic> json) =>
      _$RequestVerifyOtpFromJson(json);
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'response_gen_otp.freezed.dart';
part 'response_gen_otp.g.dart';

@freezed
abstract class OtpResult with _$OtpResult {
  const factory OtpResult({
    @JsonKey(name: "otp") String? otp,
    @JsonKey(name: "expiresIn") int? expiresIn,
  }) = _OtpResult;

  factory OtpResult.fromJson(Map<String, dynamic> json) =>
      _$OtpResultFromJson(json);
}

@freezed
abstract class OtpError with _$OtpError {
  const factory OtpError({
    @JsonKey(name: "retryAfter") @Default(0) int retryAfter,
  }) = _OtpError;

  factory OtpError.fromJson(Map<String, dynamic> json) =>
      _$OtpErrorFromJson(json);
}

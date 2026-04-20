import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_error_response.freezed.dart';
part 'login_error_response.g.dart';

@freezed
abstract class LoginErrorResponse with _$LoginErrorResponse {
  const factory LoginErrorResponse({
    @JsonKey(name: "emailOrUsername") String? emailOrUsername,
  }) = _LoginErrorResponse;

  factory LoginErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginErrorResponseFromJson(json);
}

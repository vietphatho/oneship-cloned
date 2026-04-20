import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_fcm_token_request.freezed.dart';
part 'update_fcm_token_request.g.dart';

@freezed
abstract class UpdateFcmTokenRequest with _$UpdateFcmTokenRequest {
  const factory UpdateFcmTokenRequest({@JsonKey(name: "token") String? token}) =
      _UpdateFcmTokenRequest;

  factory UpdateFcmTokenRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateFcmTokenRequestFromJson(json);
}

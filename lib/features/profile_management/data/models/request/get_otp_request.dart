import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_otp_request.freezed.dart';
part 'get_otp_request.g.dart';

@freezed
abstract class GetOtpRequest with _$GetOtpRequest {
  const factory GetOtpRequest({@JsonKey(name: "phone") String? phone}) = _GetOtpRequest;

  factory GetOtpRequest.fromJson(Map<String, dynamic> json) =>
      _$GetOtpRequestFromJson(json);
}

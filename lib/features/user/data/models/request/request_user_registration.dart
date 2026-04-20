import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_user_registration.freezed.dart';
part 'request_user_registration.g.dart';

@freezed
abstract class RequestUserRegistration with _$RequestUserRegistration {
  const factory RequestUserRegistration({
    @Default("shipper") String ownerType,
    String? documentType,
    String? documentNumber,
    String? dateOfIssue,
    String? placeOfIssue,
    String? expirationDate,
    String? fullName,
    String? dateOfBirth,
    String? documentClass,
    String? gender,
    List<String>? files,
  }) = _RequestUserRegistration;

  factory RequestUserRegistration.fromJson(Map<String, dynamic> json) =>
      _$RequestUserRegistrationFromJson(json);
}

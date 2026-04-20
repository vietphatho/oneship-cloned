import 'package:freezed_annotation/freezed_annotation.dart';

part 'get_user_documents_response.freezed.dart';
part 'get_user_documents_response.g.dart';

@freezed
abstract class GetUserDocumentsResponse with _$GetUserDocumentsResponse {
  const factory GetUserDocumentsResponse({
    @JsonKey(name: "data") List<UserDocument>? data,
  }) = _GetUserDocumentsResponse;

  factory GetUserDocumentsResponse.fromJson(Map<String, dynamic> json) =>
      _$GetUserDocumentsResponseFromJson(json);
}

@freezed
abstract class UserDocument with _$UserDocument {
  const factory UserDocument({
    @JsonKey(name: "id") String? id,
    @JsonKey(name: "ownerId") String? ownerId,
    @JsonKey(name: "ownerType") String? ownerType,
    @JsonKey(name: "documentType") String? documentType,
    @JsonKey(name: "documentName") String? documentName,
    @JsonKey(name: "documentDescription") String? documentDescription,
    @JsonKey(name: "documentNumber") String? documentNumber,
    @JsonKey(name: "fileUrls") List<DocumentImage>? fileUrls,
    @JsonKey(name: "isVerified") bool? isVerified,
    @JsonKey(name: "dateOfIssue") DateTime? dateOfIssue,
    @JsonKey(name: "expirationDate") DateTime? expirationDate,
    @JsonKey(name: "placeOfIssue") String? placeOfIssue,
    @JsonKey(name: "verificationNote") String? verificationNote,
    @JsonKey(name: "createdAt") DateTime? createdAt,
    @JsonKey(name: "fullName") String? fullName,
    @JsonKey(name: "dateOfBirth") DateTime? dateOfBirth,
    @JsonKey(name: "documentClass") String? documentClass,
    @JsonKey(name: "gender") String? gender,
  }) = _UserDocument;

  factory UserDocument.fromJson(Map<String, dynamic> json) =>
      _$UserDocumentFromJson(json);
}

@freezed
abstract class DocumentImage with _$DocumentImage {
  const factory DocumentImage({
    @JsonKey(name: "url") String? url,
    @JsonKey(name: "caption") String? caption,
  }) = _DocumentImage;

  factory DocumentImage.fromJson(Map<String, dynamic> json) =>
      _$DocumentImageFromJson(json);
}

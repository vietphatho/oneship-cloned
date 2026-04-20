import 'package:freezed_annotation/freezed_annotation.dart';

part 'check_document_result.freezed.dart';
part 'check_document_result.g.dart';

@freezed
abstract class CheckDocumentResult with _$CheckDocumentResult {
  const factory CheckDocumentResult({
    @Default(false) bool isFull,
    @Default(false) bool hasNationalId,
    @Default(false) bool hasDrivingLicense,
    @Default(false) bool hasUserRelationship,
    @Default(false) bool hasPaymentCard,
  }) = _CheckDocumentResult;

  factory CheckDocumentResult.fromJson(Map<String, dynamic> json) =>
      _$CheckDocumentResultFromJson(json);
}

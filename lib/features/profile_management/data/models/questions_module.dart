import 'package:freezed_annotation/freezed_annotation.dart';

part 'questions_module.freezed.dart';
part 'questions_module.g.dart';

@freezed
abstract class QuestionsModule with _$QuestionsModule {
  const factory QuestionsModule({
    @JsonKey(name: "title_key") String? titleKey,
    @JsonKey(name: "data") List<QuestionDetail>? data,
  }) = _QuestionsModule;

  factory QuestionsModule.fromJson(Map<String, dynamic> json) =>
      _$QuestionsModuleFromJson(json);
}

@freezed
abstract class QuestionDetail with _$QuestionDetail {
  const factory QuestionDetail({
    @JsonKey(name: "title_key") String? titleKey,
    @JsonKey(name: "id") String? id,
  }) = _QuestionDetail;

  factory QuestionDetail.fromJson(Map<String, dynamic> json) =>
      _$QuestionDetailFromJson(json);
}

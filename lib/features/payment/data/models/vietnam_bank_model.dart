import 'package:freezed_annotation/freezed_annotation.dart';

part 'vietnam_bank_model.freezed.dart';
part 'vietnam_bank_model.g.dart';

@freezed
abstract class VietnamBankModel with _$VietnamBankModel {
  const factory VietnamBankModel({
    @JsonKey(name: "shortName") String? shortName,
    @JsonKey(name: "bankCode") String? bankCode,
    @JsonKey(name: "logoUrl") String? logoUrl,
  }) = _VietnamBankModel;

  factory VietnamBankModel.fromJson(Map<String, dynamic> json) =>
      _$VietnamBankModelFromJson(json);
}

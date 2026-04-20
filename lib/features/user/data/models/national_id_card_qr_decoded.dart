import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';

part 'national_id_card_qr_decoded.freezed.dart';
part 'national_id_card_qr_decoded.g.dart';

@freezed
abstract class NationalIdCardQrDecoded with _$NationalIdCardQrDecoded {
  const factory NationalIdCardQrDecoded({
    @JsonKey(name: "id") required String id,
    @JsonKey(name: "oldId") required String oldId,
    @JsonKey(name: "fullName") required String fullName,
    @JsonKey(name: "birthdate") required String birthdate,
    @JsonKey(name: "gender") required String gender,
    @JsonKey(name: "address") required String address,
    @JsonKey(name: "issuanceDate") required String issuanceDate,
  }) = _NationalIdCardQrDecoded;

  factory NationalIdCardQrDecoded.fromJson(Map<String, dynamic> json) =>
      _$NationalIdCardQrDecodedFromJson(json);

  factory NationalIdCardQrDecoded.fromRawData(String rawData) {
    final parts = rawData.split('|');

    return NationalIdCardQrDecoded(
      id: parts.elementAtOrNull(0) ?? '',
      oldId: parts.elementAtOrNull(1) ?? '',
      fullName: parts.elementAtOrNull(2) ?? '',
      birthdate: parts.elementAtOrNull(3) ?? '',
      gender: parts.elementAtOrNull(4) ?? '',
      address: parts.elementAtOrNull(5) ?? '',
      issuanceDate: parts.elementAtOrNull(6) ?? '',
    );
  }

  factory NationalIdCardQrDecoded.empty() {
    return const NationalIdCardQrDecoded(
      id: '',
      oldId: '',
      fullName: '',
      birthdate: '',
      gender: '',
      address: '',
      issuanceDate: '',
    );
  }
}

extension NationalIdCardQrDecodedExtension on NationalIdCardQrDecoded {
  DateTime? get birthDateTime {
    try {
      return DateFormat("ddMMyyyy").parseStrict(birthdate);
    } catch (e) {
      return null;
    }
  }

  DateTime? get issuanceDateTime {
    try {
      return DateFormat("ddMMyyyy").parseStrict(issuanceDate);
    } catch (e) {
      return null;
    }
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'remove_odrs_from_pkg_response.freezed.dart';
part 'remove_odrs_from_pkg_response.g.dart';

@freezed
abstract class RemoveOdrsFromPkgResponse with _$RemoveOdrsFromPkgResponse {
  const factory RemoveOdrsFromPkgResponse({
    @JsonKey(name: "isApproved") bool? isApproved,
    @JsonKey(name: "type") String? type,
  }) = _RemoveOdrsFromPkgResponse;

  factory RemoveOdrsFromPkgResponse.fromJson(Map<String, dynamic> json) =>
      _$RemoveOdrsFromPkgResponseFromJson(json);
}

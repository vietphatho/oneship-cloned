import 'package:freezed_annotation/freezed_annotation.dart';

part 'remove_ords_from_pkg_request.freezed.dart';
part 'remove_ords_from_pkg_request.g.dart';

@freezed
abstract class RemoveOrdsFromPkgRequest with _$RemoveOrdsFromPkgRequest {
  const factory RemoveOrdsFromPkgRequest({
    @JsonKey(name: "orderIds") List<String>? orderIds,
  }) = _RemoveOrdsFromPkgRequest;

  factory RemoveOrdsFromPkgRequest.fromJson(Map<String, dynamic> json) =>
      _$RemoveOrdsFromPkgRequestFromJson(json);
}

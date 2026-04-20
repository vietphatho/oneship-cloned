import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_user_relative.freezed.dart';
part 'request_user_relative.g.dart';

RequestUserRelative requestUserRelativeFromJson(String str) =>
    RequestUserRelative.fromJson(json.decode(str));

String requestUserRelativeToJson(RequestUserRelative data) =>
    json.encode(data.toJson());

@freezed
abstract class RequestUserRelative with _$RequestUserRelative {
  const factory RequestUserRelative({
    String? relativeName,
    String? relationship,
    String? phoneNumber,
    String? fullAddress,
    int? wardCode,
    int? provinceCode,
    String? wardName,
    String? provinceName,
  }) = _RequestUserRelative;

  factory RequestUserRelative.fromJson(Map<String, dynamic> json) =>
      _$RequestUserRelativeFromJson(json);
}

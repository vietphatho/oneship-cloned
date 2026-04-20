import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_setting_group.freezed.dart';
part 'notification_setting_group.g.dart';

@freezed
abstract class NotificationSettingGroup with _$NotificationSettingGroup {
  const factory NotificationSettingGroup({
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "data") List<NotificationSettingDetail>? data,
  }) = _NotificationSettingGroup;

  factory NotificationSettingGroup.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingGroupFromJson(json);
}

@freezed
abstract class NotificationSettingDetail with _$NotificationSettingDetail {
  const factory NotificationSettingDetail({
    @JsonKey(name: "type") String? type,
    @JsonKey(name: "title_key") String? titleKey,
    @JsonKey(name: "description_key") String? descriptionKey,
  }) = _NotificationSettingDetail;

  factory NotificationSettingDetail.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingDetailFromJson(json);
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_setting_type.freezed.dart';
part 'notification_setting_type.g.dart';

@freezed
abstract class NotificationSettingType with _$NotificationSettingType {
  const factory NotificationSettingType({
    @JsonKey(name: "title") String? title,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "icon") String? icon,
  }) = _NotificationSettingType;

  factory NotificationSettingType.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingTypeFromJson(json);
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cropped_image_info.freezed.dart';
part 'cropped_image_info.g.dart';

@freezed
abstract class CroppedImageInfo with _$CroppedImageInfo {
  const factory CroppedImageInfo({
    @JsonKey(name: "x") double? x,
    @JsonKey(name: "y") double? y,
    @JsonKey(name: "width") double? width,
    @JsonKey(name: "height") double? height,
    @JsonKey(name: "previewWidth") double? previewWidth,
    @JsonKey(name: "previewHeight") double? previewHeight,
  }) = _CroppedImageInfo;

  factory CroppedImageInfo.fromJson(Map<String, dynamic> json) =>
      _$CroppedImageInfoFromJson(json);
}

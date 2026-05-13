import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/shop_detail.dart';

part 'assigned_package.freezed.dart';
part 'assigned_package.g.dart';

@freezed
abstract class AssignedPackage with _$AssignedPackage {
  const factory AssignedPackage({
    @JsonKey(name: "packageId") @Default("") String? id,
    String? shipperId,
    String? type,
    ShopDetail? shop,
    int? orderCount,
    @Default(0) int distance,
    @Default(0) int duration,
    int? batchIndex,
    dynamic parentPackageId,
    String? timestamp,
    @Default(0) int timeoutSeconds,
    String? shopAddress,
    String? firstOrderAddress,
    String? lastOrderAddress,
    @JsonKey(name: "totalCollectAmount") @Default(0) int cod,
    @Default(0) int totalDeliveryFee,
    @JsonKey(name: "totalShippingFee") @Default(0) int shippingFee,
    @JsonKey(name: "isMandatory") @Default(false) bool isMandatory,
    @JsonKey(name: "message") String? message,
  }) = _AssignedPackage;

  factory AssignedPackage.fromJson(Map<String, dynamic> json) =>
      _$AssignedPackageFromJson(json);
}

// extension AssignedPackageExt on AssignedPackage {
//   int getRemainingTimeOut() {
//     final DateTime now = DateTime.now();
//     final activeTime = DateTime.tryParse(timestamp ?? "")?.toLocal();
//     final diff = now.difference(activeTime ?? now).inSeconds;
//     return timeoutSeconds - diff;
//   }
// }

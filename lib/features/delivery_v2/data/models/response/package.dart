import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/route_path.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/shop_detail.dart';

part 'package.freezed.dart';
part 'package.g.dart';

@freezed
abstract class Package with _$Package {
  const factory Package({
    @JsonKey(name: "packageId") @Default("") String id,
    @JsonKey(name: "shop") ShopDetail? shop,
    @JsonKey(name: "shipperId") String? shipperId,
    @JsonKey(name: "status") String? status,
    @JsonKey(name: "tspRoute") RoutePath? tspRoute,
    @JsonKey(name: "orders") @Default([]) List<OrderModel> orders,
    @JsonKey(name: "packageType") String? packageType,
    @JsonKey(name: "packageData") AssignedPackage? packageData,
  }) = _Package;

  factory Package.fromJson(Map<String, dynamic> json) =>
      _$PackageFromJson(json);
}

// extension PackageExtension on Package {
//   PackageStatus get packageStatus =>
//       PackageStatus.values.firstWhereOrNull((e) => e.value == status) ??
//       PackageStatus.pending;

//   LatLng? get shopCoor => shop?.coordinates?.latLng;
// }

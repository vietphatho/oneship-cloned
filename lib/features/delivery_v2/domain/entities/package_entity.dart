import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/base_coordinates.dart';
import 'package:oneship_mobile/features/delivery_v2/data/enum.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/package.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/assigned_package_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/order_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/route_path_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/shop_detail_entity.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

part 'package_entity.freezed.dart';
part 'package_entity.g.dart';

@freezed
abstract class PackageEntity with _$PackageEntity {
  const PackageEntity._();

  const factory PackageEntity({
    @Default("") String id,
    ShopDetailEntity? shop,
    String? shipperId,
    String? status,
    RoutePathEntity? routeData,
    @Default([]) List<OrderEntity> orders,
    String? packageType,
    AssignedPackageEntity? assignedPkgData,
  }) = _PackageEntity;

  factory PackageEntity.fromJson(Map<String, dynamic> json) =>
      _$PackageEntityFromJson(json);

  Map<String, dynamic> toJson();

  factory PackageEntity.from(Package dto) {
    return PackageEntity(
      id: dto.id,
      shop: dto.shop != null ? ShopDetailEntity.fromDto(dto.shop!) : null,
      shipperId: dto.shipperId,
      status: dto.status,
      routeData:
          dto.tspRoute != null ? RoutePathEntity.fromDto(dto.tspRoute!) : null,
      orders: dto.orders.map((e) => OrderEntity.fromDto(e)).toList(),
      packageType: dto.packageType,
      assignedPkgData:
          dto.packageData != null
              ? AssignedPackageEntity.fromDto(dto.packageData!)
              : null,
    );
  }

  PackageStatus get packageStatus =>
      PackageStatus.values.firstWhereOrNull((e) => e.value == status) ??
      PackageStatus.pending;

  LatLng? get shopCoor => shop?.coordinates?.latLng;
}

extension PackageExtension on Package {
  PackageStatus get packageStatus =>
      PackageStatus.values.firstWhereOrNull((e) => e.value == status) ??
      PackageStatus.pending;

  LatLng? get shopCoor => shop?.coordinates?.latLng;
}

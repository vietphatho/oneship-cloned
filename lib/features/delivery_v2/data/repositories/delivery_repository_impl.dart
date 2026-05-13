import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/data/data_sources/delivery_api.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/request/confirm_complete_delivery_request.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/request/get_routing_request.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/cancel_delivery_reason.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/cancel_delivery_reason_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/existed_package_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/route_path_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/scanning_ord_info_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/transfered_shipper_info_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@LazySingleton(as: DeliveryRepository)
class DeliveryRepositoryImpl extends DeliveryRepository {
  final DeliveryApi _api;

  DeliveryRepositoryImpl(this._api);
  @override
  Future<Resource> acceptPackage(String packageId) {
    return request(() => _api.acceptPackage(packageId));
  }

  @override
  Future<Resource> rejectPackage(String packageId) async {
    return request<dynamic, dynamic>(() => _api.rejectPackage(packageId));
  }

  @override
  Future<Resource> startDelivery(String packageId) {
    return request(() => _api.startDelivery(packageId));
  }

  @override
  Future<Resource> getFailedOrdersHistory(String userId) {
    return request(() => _api.getFailedOrdersHistory(userId));
  }

  @override
  Future<Resource<List<CancelDeliveryReasonEntity>>>
  getDeliveryFailReason() async {
    final response = await request<List<CancelDeliveryReason>, dynamic>(
      () => _api.getDeliveryFailReason(),
    );
    return response.parse(
      (dto) => dto.map((e) => CancelDeliveryReasonEntity.from(e)).toList(),
    );
  }

  @override
  Future<Resource<TransferedShipperInfoEntity>>
  getTransferedShipperInfo() async {
    final response = await request(() => _api.getTransferedShipperInfo());
    return response.parse((origin) => TransferedShipperInfoEntity.from(origin));
  }

  @override
  Future<Resource> confirmTakeOver({
    required String transferId,
    required List<String> imgs,
  }) {
    return request(
      () => _api.confirmTakeOver(
        transferId: transferId,
        files: imgs.map((img) => MultipartFile.fromFileSync(img)).toList(),
      ),
    );
  }

  @override
  Future<Resource> trackDeliveryCalling({
    required String pkgId,
    required String ordId,
  }) {
    return request(
      () => _api.trackDeliveryCalling(packageId: pkgId, orderId: ordId),
    );
  }

  @override
  Future<Resource> confirmFullQuantity(String packageId) {
    return request(() => _api.confirmFullQty(packageId));
  }

  @override
  Future<Resource> confirmPickUp(
    String packageId, {
    required List<String> imgs,
  }) {
    return request(
      () => _api.confirmPickUp(
        packageId,
        files: imgs.map((path) => MultipartFile.fromFileSync(path)).toList(),
      ),
    );
  }

  @override
  Future<Resource<ExistedPackageEntity>> fetchExistedPackage() async {
    final response = await request<ExistedPackageResponse, dynamic>(
      () => _api.fetchExistedPkg(),
    );
    return response.parse<ExistedPackageEntity>(
      (dto) => ExistedPackageEntity.fromDto(dto),
    );
  }

  @override
  Future<Resource<List<ScanningOrdInfoEntity>>> getOrdersInfoFromPackage(
    String packageId, {
    String? orderSortOrder,
  }) async {
    final response = await request(
      () => _api.getOrdsInfoFromPkg(packageId, orderSortOrder: orderSortOrder),
    );
    return response.parse<List<ScanningOrdInfoEntity>>(
      (dto) =>
          dto.orders?.map((e) => ScanningOrdInfoEntity.from(e)).toList() ?? [],
    );
  }

  @override
  Future<Resource> scanOrder({
    required String packageId,
    required String trackingCode,
  }) {
    return request(
      () => _api.scanOdr(packageId: packageId, trackingCode: trackingCode),
    );
  }

  @override
  Future<Resource> startPickUp(
    String packageId, {
    required CoordinatesEntity coordinates,
  }) {
    return request(() => _api.startPickUp(packageId, body: coordinates));
  }

  @override
  Future<Resource> updateShippingStatus({
    required String packageId,
    required String orderId,
  }) {
    return request<dynamic, dynamic>(
      () => _api.updateShippingStatus(packageId, orderId: orderId),
    );
  }

  @override
  Future<Resource> confirmArrivedAtDelivery({
    required String packageId,
    required String orderId,
    required CoordinatesEntity coordinates,
  }) {
    return request(
      () => _api.confirmArrivedAtDelivery(
        packageId: packageId,
        orderId: orderId,
        body: coordinates,
      ),
    );
  }

  @override
  Future<Resource> confirmArrivedAtShop(
    String packageId, {
    required CoordinatesEntity coordinates,
  }) {
    return request(
      () => _api.confirmArrivedAtShop(packageId, body: coordinates),
    );
  }

  @override
  Future<Resource> confirmCompleteDelivery(
    ConfirmCompleteDeliveryRequest body,
  ) {
    return request(
      () => _api.confirmCompleteDelivery(
        packageId: body.packageId ?? "",
        orderId: body.orderId ?? "",
        status: body.status ?? "",
        longitude: body.longitude,
        latitude: body.latitude,
        files:
            body.files.map((path) => MultipartFile.fromFileSync(path)).toList(),
      ),
    );
  }

  @override
  Future<Resource<RoutePathEntity>> getRouting(GetRoutingRequest body) async {
    final response = await request(() => _api.getRouting(body));
    return response.parse((dto) => RoutePathEntity.fromDto(dto));
  }
}

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery/data/data_source/delivery_api.dart';
import 'package:oneship_mobile/features/delivery/data/models/lat_lng_model.dart';
import 'package:oneship_mobile/features/delivery/data/models/request/request_complete_delivery.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/fail_reasons.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/route_path.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/transfered_shipper_info_response.dart';
import 'package:oneship_mobile/features/delivery/domain/repository/delivery_repository.dart';

@LazySingleton(as: DeliveryRepository)
class DeliveryRepositoryImpl extends DeliveryRepository {
  final DeliveryApi _api;

  DeliveryRepositoryImpl(this._api);
  @override
  Future<Resource> acceptPackage(String packageId) {
    return request(() => _api.acceptPackage(packageId));
  }

  @override
  Future<Resource> pickupPackage(String packageId, LatLngModel latlng) {
    return request(() => _api.pickupPackage(packageId, {...latlng.toJson()}));
  }

  @override
  Future<Resource> rejectPackage(String packageId) async {
    return request<dynamic, dynamic>(() => _api.rejectPackage(packageId));
  }

  @override
  Future<Resource<GetPackagesListResponse>> getOrderPackagesList(
    String batchId, {
    String? orderSortOrder,
  }) {
    return request(
      () => _api.getOrderPackagesList(batchId, orderSortOrder: orderSortOrder),
    );
  }

  @override
  Future<Resource> validateExistedOrder({
    required String packageId,
    required String trackingCode,
  }) {
    return request(
      () => _api.validateExistedOrder(
        packageId: packageId,
        trackingCode: trackingCode,
      ),
    );
  }

  @override
  Future<Resource> confirmOrderQuantity(String packageId) {
    return request(() => _api.confirmOrderQuantity(packageId));
  }

  @override
  Future<Resource> confirmReceiveOrders(
    String packageId, {
    required List<String> pickUpImages,
  }) async {
    return request(
      () => _api.confirmReceiveOrders(
        packageId,
        files:
            pickUpImages
                .map((path) => MultipartFile.fromFileSync(path))
                .toList(),
      ),
    );
  }

  @override
  Future<Resource> startDelivery(String packageId) {
    return request(() => _api.startDelivery(packageId));
  }

  @override
  Future<Resource> confirmArrivedAtShop(
    String packageId,
    LatLngModel latLng,
  ) async {
    return request(() => _api.confirmArrivedAtShop(packageId, latLng.toJson()));
  }

  @override
  Future<Resource> confirmArrivedAtDelivery({
    required String packageId,
    required String orderId,
    required LatLngModel latLng,
  }) {
    return request(
      () => _api.confirmArrivedAtDelivery(
        packageId: packageId,
        orderId: orderId,
        body: latLng,
      ),
    );
  }

  @override
  Future<Resource> confirmCompleteDelivery(
    RequestCompleteDelivery requestComplete,
  ) {
    return request(
      () => _api.confirmCompleteDelivery(
        requestComplete.packageId!,
        requestComplete.orderId!,
        requestComplete.status!,
        requestComplete.failureReason,
        requestComplete.notes,
        requestComplete.recipientName,
        requestComplete.recipientPhone,
        requestComplete.longitude,
        requestComplete.latitude,
        requestComplete.files
            .map((path) => MultipartFile.fromFileSync(path))
            .toList(),
      ),
    );
  }

  @override
  Future<Resource<ExistedPackageResponse>> getShipperActivePackage() {
    return request<ExistedPackageResponse, dynamic>(
      () => _api.getShipperActivePackage(),
    );
  }

  @override
  Future<Resource> getFailedOrdersHistory(String userId) {
    return request(() => _api.getFailedOrdersHistory(userId));
  }

  @override
  Future<Resource> updateShippingStatus(String packageId, String orderId) {
    return request<dynamic, dynamic>(
      () => _api.updateShippingStatus(packageId, orderId),
    );
  }

  @override
  Future<Resource<List<FailReasons>>> getDeliveryFailReason() {
    return request<List<FailReasons>, dynamic>(
      () => _api.getDeliveryFailReason(),
    );
  }

  @override
  Future<Resource<RoutePath>> getRouting(Map<String, dynamic> points) {
    return request<RoutePath, dynamic>(() => _api.getRouting(points));
  }

  @override
  Future<Resource<TransferedShipperInfo>> getTransferedShipperInfo() async {
    final response = await request(() => _api.getTransferedShipperInfo());
    return response.parse((origin) => origin.data!);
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
  Future<Resource> dropPackage(String pkgId) {
    return request(() => _api.dropPackage(pkgId));
  }
}

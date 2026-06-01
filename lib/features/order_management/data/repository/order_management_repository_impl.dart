import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';
import 'package:oneship_mobile/features/order_management/data/data_source/order_management_api.dart';
import 'package:oneship_mobile/features/order_management/data/models/request/remove_ords_from_pkg_request.dart';
import 'package:oneship_mobile/features/order_management/data/models/request/return_orders_request.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_delivery_history_response.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_nearby_hubs_response.dart';
import 'package:oneship_mobile/features/order_management/data/repository/order_management_repository.dart';

@LazySingleton(as: OrderManagementRepository)
class OrderManagementRepositoryImpl extends OrderManagementRepository {
  final OrderManagementApi _api;

  OrderManagementRepositoryImpl(this._api);

  @override
  Future<Resource<GetDeliveryHistoryResponse>> getDeliveryHistory({
    String? orderId,
    String? shipperId,
    String? status,
    String? recipientName,
    String? recipientPhone,
    bool? isVerified,
    String? deliveryFrom,
    String? deliveryTo,
    String? createdFrom,
    String? createdTo,
    String? sortBy,
    String? sortOrder,
    int? page,
    int? limit,
  }) {
    return request(
      () => _api.getDeliveryHistory(
        orderId: orderId,
        shipperId: shipperId,
        status: status,
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        isVerified: isVerified,
        deliveryFrom: deliveryFrom,
        deliveryTo: deliveryTo,
        createdFrom: createdFrom,
        createdTo: createdTo,
        sortBy: sortBy,
        sortOrder: sortOrder,
        page: page,
        limit: limit,
      ),
    );
  }

  @override
  Future<Resource<GetNearbyHubsResponse>> getNearbyHubs({
    required double latitude,
    required double longitude,
    int? limit,
  }) {
    return request(
      () => _api.getNearbyHubs(
        latitude: latitude,
        longitude: longitude,
        limit: limit,
      ),
    );
  }

  @override
  Future<Resource> returnOrdersToHub({
    required String hubId,
    required ReturnOrdersRequest requestBody,
  }) {
    return request(
      () => _api.returnOrdersToHub(hubId: hubId, body: requestBody),
    );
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
  Future<Resource> removeOrdsFromPkg(
    String pkgId, {
    required List<String> ordIds,
  }) {
    final body = RemoveOrdsFromPkgRequest(orderIds: ordIds);
    return request(() => _api.removeOrdsFromPkg(pkgId, body: body));
  }
}

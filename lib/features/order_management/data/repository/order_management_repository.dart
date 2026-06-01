import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';
import 'package:oneship_mobile/features/order_management/data/models/request/return_orders_request.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_delivery_history_response.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_nearby_hubs_response.dart';

abstract class OrderManagementRepository extends BaseRepository {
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
  });

  Future<Resource<GetNearbyHubsResponse>> getNearbyHubs({
    required double latitude,
    required double longitude,
    int? limit,
  });

  Future<Resource> returnOrdersToHub({
    required String hubId,
    required ReturnOrdersRequest requestBody,
  });

  Future<Resource<GetPackagesListResponse>> getOrderPackagesList(
    String batchId, {
    String? orderSortOrder,
  });

  Future<Resource> validateExistedOrder({
    required String packageId,
    required String trackingCode,
  });

  Future<Resource> confirmOrderQuantity(String packageId);

  Future<Resource> removeOrdsFromPkg(
    String pkgId, {
    required List<String> ordIds,
  });
}

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';
import 'package:oneship_mobile/features/order_management/data/models/request/remove_ords_from_pkg_request.dart';
import 'package:oneship_mobile/features/order_management/data/models/request/return_orders_request.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_delivery_history_response.dart';
import 'package:oneship_mobile/features/order_management/data/models/response/get_nearby_hubs_response.dart';
import 'package:retrofit/retrofit.dart';

part 'order_management_api.g.dart';

@lazySingleton
@RestApi()
abstract class OrderManagementApi {
  @factoryMethod
  factory OrderManagementApi(Dio dio) = _OrderManagementApi;

  @GET("/api/v1/shippers/delivery-confirmations")
  Future<BaseResponse<GetDeliveryHistoryResponse, BaseError>>
  getDeliveryHistory({
    @Query("orderId") String? orderId,
    @Query("shipperId") String? shipperId,
    @Query("status") String? status,
    @Query("recipientName") String? recipientName,
    @Query("recipientPhone") String? recipientPhone,
    @Query("isVerified") bool? isVerified,
    @Query("deliveryFrom") String? deliveryFrom,
    @Query("deliveryTo") String? deliveryTo,
    @Query("createdFrom") String? createdFrom,
    @Query("createdTo") String? createdTo,
    @Query("sortBy") String? sortBy,
    @Query("sortOrder") String? sortOrder,
    @Query("page") int? page,
    @Query("limit") int? limit,
  });

  @GET("/api/v1/hub/nearby")
  Future<BaseResponse<GetNearbyHubsResponse, BaseError>> getNearbyHubs({
    @Query("latitude") required double latitude,
    @Query("longitude") required double longitude,
    @Query("limit") int? limit,
  });

  @POST("/api/v1/hub/{hubId}/return-to-hub")
  Future<BaseResponse<dynamic, BaseError>> returnOrdersToHub({
    @Path("hubId") required String hubId,
    @Body() required ReturnOrdersRequest body,
  });

  @GET("/api/v1/packages/{id}/check")
  Future<BaseResponse<GetPackagesListResponse, BaseError>> getOrderPackagesList(
    @Path("id") String batchId, {
    @Query("orderSortOrder") String? orderSortOrder,
  });

  @POST("/api/v1/packages/{id}/scan-tracking-code/{trackingCode}")
  Future<BaseResponse<dynamic, BaseError>> validateExistedOrder({
    @Path("id") required String packageId,
    @Path("trackingCode") required String trackingCode,
  });

  @POST("/api/v1/packages/{id}/confirm-quantity")
  Future<BaseResponse<dynamic, BaseError>> confirmOrderQuantity(
    @Path("id") String packageId,
  );

  @POST("/api/v1/packages/{id}/request-remove-orders")
  Future<BaseResponse<dynamic, BaseError>> removeOrdsFromPkg(
    @Path("id") String packageId, {
    @Body() required RemoveOrdsFromPkgRequest body,
  });
}

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/lat_lng_model.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/fail_reasons.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/route_path.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/transfered_shipper_info_response.dart';
import 'package:retrofit/retrofit.dart';

part 'delivery_api.g.dart';

@lazySingleton
@RestApi()
abstract class DeliveryApi {
  @factoryMethod
  factory DeliveryApi(Dio dio) = _DeliveryApi;

  @MultiPart()
  @POST('/api/v1/shippers/delivery-confirmation')
  Future createDeliveryConfirmation(
    @Part(name: "orderId") String orderId,
    @Part(name: "status") String status,
    @Part(name: "notes") String? notes,
    @Part(name: "recipientName") String? recipientName,
    @Part(name: "recipientPhone") String? recipientPhone,
    @Part(name: "deliveryAddress") String? deliveryAddress,
    @Part(name: "longitude") double? longitude,
    @Part(name: "latitude") double? latitude,
    @Part(name: "deliveryTime") DateTime? deliveryTime,
    @Part(name: "failureReason") String? failureReason,
    @Part(name: "codAmount") double? codAmount,
    @Part(name: "files") List<MultipartFile>? files,
  );

  @POST("/api/v1/packages/{packageId}/pickup")
  Future<BaseResponse> pickupPackage(
    @Path("packageId") String packageId,
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/v1/packages/{packageId}/accept")
  Future<BaseResponse<dynamic, dynamic>> acceptPackage(
    @Path("packageId") String packageId,
  );

  @POST("/api/v1/packages/{packageId}/reject")
  Future<BaseResponse<dynamic, dynamic>> rejectPackage(
    @Path("packageId") String packageId,
  );

  @POST("/api/v1/packages/{id}/drop")
  Future<BaseResponse> dropPackage(@Path("id") String pkgId);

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

  @MultiPart()
  @POST("/api/v1/packages/{packageId}/confirm-pickup")
  Future<BaseResponse<dynamic, BaseError>> confirmReceiveOrders(
    @Path("packageId") String packageId, {
    @Part(name: "files") required List<MultipartFile>? files,
  });

  @POST("/api/v1/packages/{packageId}/start-delivery")
  Future<BaseResponse> startDelivery(@Path("packageId") String packageId);

  @POST("/api/v1/packages/{packageId}/arrive-at-shop")
  Future<BaseResponse<dynamic, dynamic>> confirmArrivedAtShop(
    @Path("packageId") String packageId,
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/v1/packages/{packageId}/order/{orderId}/arrive-at-delivery")
  Future<BaseResponse> confirmArrivedAtDelivery({
    @Path("packageId") required String packageId,
    @Path("orderId") required String orderId,
    @Body() required LatLngModel body,
  });

  @POST("/api/v1/packages/{packageId}/order/{orderId}/complete-delivery")
  Future<BaseResponse<dynamic, dynamic>> confirmCompleteDelivery(
    @Path("packageId") String packageId,
    @Path("orderId") String orderId,
    @Part(name: "status") String status,
    @Part(name: "failureReason") String? failureReason,
    @Part(name: "notes") String? notes,
    @Part(name: "recipientName") String? recipientName,
    @Part(name: "recipientPhone") String? recipientPhone,
    @Part(name: "longitude") double? longitude,
    @Part(name: "latitude") double? latitude,
    @Part(name: "files") List<MultipartFile>? files,
  );

  @POST("/api/v1/shippers/transfers/confirm")
  Future<BaseResponse> confirmTakeOver({
    @Part(name: "transferId") required String transferId,
    @Part(name: "files") required List<MultipartFile>? files,
  });

  @GET("/api/v1/shippers/runtime-state")
  Future<BaseResponse<ExistedPackageResponse, dynamic>>
  getShipperActivePackage();

  @GET("/api/v1/shippers/runtime-state")
  Future<BaseResponse<TransferedShipperInfoResponse, dynamic>>
  getTransferedShipperInfo();

  @GET("/api/v1/shippers/{userId}/failed-orders-history")
  Future<BaseResponse<dynamic, dynamic>> getFailedOrdersHistory(
    @Path("userId") String userId,
  );

  @POST("/api/v1/packages/{packageId}/order/{orderId}/update-shipping")
  Future<BaseResponse<dynamic, dynamic>> updateShippingStatus(
    @Path("packageId") String packageId,
    @Path("orderId") String orderId,
  );

  @GET("/api/v1/orders/delivery-fail-reasons")
  Future<BaseResponse<List<FailReasons>, dynamic>> getDeliveryFailReason();

  @POST("/api/v1/vietmap/route")
  Future<BaseResponse<RoutePath, BaseError>> getRouting(
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/v1/packages/{packageId}/order/{orderId}/shipper-call-count")
  Future<BaseResponse> trackDeliveryCalling({
    @Path("packageId") required String packageId,
    @Path("orderId") required String orderId,
  });
}

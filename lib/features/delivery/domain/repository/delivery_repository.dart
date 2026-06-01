import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery/data/models/lat_lng_model.dart';
import 'package:oneship_mobile/features/delivery/data/models/request/request_complete_delivery.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/fail_reasons.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/route_path.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/transfered_shipper_info_response.dart';

abstract class DeliveryRepository extends BaseRepository {
  Future<Resource> acceptPackage(String packageId);

  Future<Resource> pickupPackage(String packageId, LatLngModel latlng);

  Future<Resource> rejectPackage(String packageId);

  Future<Resource> dropPackage(String pkgId);

  Future<Resource<GetPackagesListResponse>> getOrderPackagesList(
    String batchId, {
    String? orderSortOrder,
  });

  Future<Resource> validateExistedOrder({
    required String packageId,
    required String trackingCode,
  });

  Future<Resource> confirmOrderQuantity(String packageId);

  Future<Resource> confirmReceiveOrders(
    String packageId, {
    required List<String> pickUpImages,
  });

  Future<Resource> startDelivery(String packageId);

  Future<Resource> confirmArrivedAtShop(String packageId, LatLngModel latLng);

  Future<Resource> confirmArrivedAtDelivery({
    required String packageId,
    required String orderId,
    required LatLngModel latLng,
  });

  Future<Resource> confirmCompleteDelivery(
    RequestCompleteDelivery requestComplete,
  );

  Future<Resource> confirmTakeOver({
    required String transferId,
    required List<String> imgs,
  });

  Future<Resource<ExistedPackageResponse>> getShipperActivePackage();

  Future<Resource<TransferedShipperInfo>> getTransferedShipperInfo();

  Future<Resource> getFailedOrdersHistory(String userId);

  Future<Resource> updateShippingStatus(String packageId, String orderId);

  Future<Resource<List<FailReasons>>> getDeliveryFailReason();

  Future<Resource<RoutePath>> getRouting(Map<String, dynamic> points);

  Future<Resource> trackDeliveryCalling({
    required String pkgId,
    required String ordId,
  });
}

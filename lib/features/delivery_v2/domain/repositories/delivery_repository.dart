import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/request/confirm_complete_delivery_request.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/request/get_routing_request.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/cancel_delivery_reason_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/existed_package_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/route_path_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/scanning_ord_info_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/transfered_shipper_info_entity.dart';

abstract class DeliveryRepository extends BaseRepository {
  Future<Resource> acceptPackage(String packageId);

  Future<Resource> rejectPackage(String packageId);

  Future<Resource> startPickUp(
    String packageId, {
    required CoordinatesEntity coordinates,
  });

  Future<Resource<List<ScanningOrdInfoEntity>>> getOrdersInfoFromPackage(
    String packageId, {
    String? orderSortOrder,
  });

  Future<Resource> scanOrder({
    required String packageId,
    required String trackingCode,
  });

  Future<Resource> confirmFullQuantity(String packageId);

  Future<Resource> confirmPickUp(
    String packageId, {
    required List<String> imgs,
  });

  Future<Resource> startDelivery(String packageId);

  Future<Resource> updateShippingStatus({
    required String packageId,
    required String orderId,
  });

  Future<Resource> confirmArrivedAtShop(
    String packageId, {
    required CoordinatesEntity coordinates,
  });

  Future<Resource> confirmArrivedAtDelivery({
    required String packageId,
    required String orderId,
    required CoordinatesEntity coordinates,
  });

  Future<Resource> confirmCompleteDelivery(ConfirmCompleteDeliveryRequest body);

  Future<Resource> confirmTakeOver({
    required String transferId,
    required List<String> imgs,
  });

  Future<Resource<ExistedPackageEntity>> fetchExistedPackage();

  Future<Resource<TransferedShipperInfoEntity>> getTransferedShipperInfo();

  Future<Resource> getFailedOrdersHistory(String userId);

  Future<Resource<List<CancelDeliveryReasonEntity>>> getDeliveryFailReason();

  Future<Resource<RoutePathEntity>> getRouting(GetRoutingRequest body);

  Future<Resource> trackDeliveryCalling({
    required String pkgId,
    required String ordId,
  });
}

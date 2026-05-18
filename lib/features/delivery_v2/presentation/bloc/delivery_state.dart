import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/features/delivery_v2/data/enum.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/cancel_delivery_reason_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/order_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/transfered_shipper_info_entity.dart';

part 'delivery_state.freezed.dart';

@freezed
abstract class DeliveryState with _$DeliveryState {
  const factory DeliveryState({
    @Default(false) bool isProcessing,
    @Default(DeliveryAction.none) DeliveryAction lastAction,
    Resource? actionResult,
    String? errorMessage,

    String? packageId,
    @Default(PackageStatus.pending) PackageStatus packageStatus,
    @Default([]) List<OrderEntity> orders,
    OrderEntity? currentOrder,
    @Default([]) List<CancelDeliveryReasonEntity> failReasons,

    TransferedShipperInfoEntity? transferedInfo,

    CoordinatesEntity? navigationDestination,
    CoordinatesEntity? hubCoordinates,
    @Default(false) bool isContinuingDelivery,
    NavigationType? navigationType,

    @Default('') String signaturePath,
  }) = _DeliveryState;
}

enum DeliveryAction {
  none,
  reset,
  startDelivery,
  arrivedAtDestination,
  orderCompleted,
  continued,
  returnOrderRequested,
  takeOverConfirmed,
  routeRequested,
  currentOrderUpdated,
  orderDetailViewed,
  nonSequentialConfirmed,
  nonSequentialCancelled,
  transferNavigated,
  failReasonsRequested,
  failedOrdersHistoryRequested,
  hubMarkerAdded,
  callTracked,
  activePackageAccepted,
}

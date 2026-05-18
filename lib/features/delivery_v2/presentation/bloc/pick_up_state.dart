import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/data/enum.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/scanning_ord_info_entity.dart';

part 'pick_up_state.freezed.dart';

@freezed
abstract class PickUpState with _$PickUpState {
  const factory PickUpState({
    @Default(false) bool isProcessing,
    @Default(PickUpAction.none) PickUpAction lastAction,
    Resource? actionResult,
    String? errorMessage,

    String? packageId,
    @Default(PackageStatus.pending) PackageStatus packageStatus,
    @Default([]) List<ScanningOrdInfoEntity> orders,

    CoordinatesEntity? shopCoordinates,
    CoordinatesEntity? currentLocation,
    CoordinatesEntity? navigationDestination,
    @Default([]) List<CoordinatesEntity> routePoints,
  }) = _PickUpState;
}

enum PickUpAction {
  none,
  startPickUp,
  arrivedAtShop,
  orderScanned,
  allOrdersConfirmed,
  pickUpCompleted,
  routeRequested,
  locationUpdated,
}

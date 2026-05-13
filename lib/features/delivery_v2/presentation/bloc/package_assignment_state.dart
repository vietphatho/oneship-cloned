import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/assigned_package_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/existed_package_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/transfered_shipper_info_entity.dart';

part 'package_assignment_state.freezed.dart';

@freezed
abstract class PackageAssignmentState with _$PackageAssignmentState {
  const factory PackageAssignmentState({
    @Default(false) bool isLoading,
    @Default(PackageAssignmentAction.none) PackageAssignmentAction action,

    @Default([]) List<AssignedPackageEntity> availableIncomingPkgs,
    @Default({}) Set<String> incomingPkgIds,
    required Resource isApprovedPkgResource,
    required Resource<AssignedPackageEntity> holdingPkgResource,
    required Resource<ExistedPackageEntity> existedPkgResource,
    required Resource<TransferedShipperInfoEntity>
    transferedShipperInfoResource,
  }) = _PackageAssignmentState;
}

enum PackageAssignmentAction { none }

// class PackageAssignmentInitState extends PackageAssignmentState {
//   const PackageAssignmentInitState();
// }

// class PackageAsmtIncomingAssignedState extends PackageAssignmentState {
//   final AssignedPackage pkg;

//   PackageAsmtIncomingAssignedState(this.pkg);
// }

// class PackageAsmtAcceptedState extends PackageAssignmentState {
//   final Resource pkg;

//   const PackageAsmtAcceptedState(this.pkg);
// }

// class PackageAsmtRejectedState extends PackageAssignmentState {
//   const PackageAsmtRejectedState();
// }

// /// Túi hàng đã được chấp nhận phân công cho bạn
// class PackageAsmtSelectedState extends PackageAssignmentState {
//   final String packageId;
//   const PackageAsmtSelectedState(this.packageId);
// }

// /// Túi hàng đã được phân công cho người khác
// class PackageAsmtNotSelectedState extends PackageAssignmentState {
//   const PackageAsmtNotSelectedState();
// }

// class PackageAsmtHasRequiredTaskState extends PackageAssignmentState {
//   final String packageId;

//   const PackageAsmtHasRequiredTaskState(this.packageId);
// }

// class PackageAsmtTimeOutState extends PackageAssignmentState {
//   final AssignedPackage pkg;
//   final bool isAllTimeOut;

//   PackageAsmtTimeOutState(this.pkg, {this.isAllTimeOut = false});
// }

// /// Xử lí trạng thái của túi hàng đang còn tồn tại của shipper
// class PackageAsmtGetIncompletedPkgState extends PackageAssignmentState {
//   final Resource<ExistedPackageResponse> packageExists;

//   PackageAsmtGetIncompletedPkgState(this.packageExists);
// }

// class PackageAsmtActiveStatusChangedState extends PackageAssignmentState {
//   final bool isActive;

//   const PackageAsmtActiveStatusChangedState({required this.isActive});
// }

// class PackageAsmtResetState extends PackageAssignmentState {
//   const PackageAsmtResetState();
// }

// class PackageAsmtGetTransferedShipperInfoState extends PackageAssignmentState {
//   final Resource<TransferedShipperInfo> resource;

//   const PackageAsmtGetTransferedShipperInfoState(this.resource);
// }

// class PackageAsmtRefreshedPkgDataState extends PackageAssignmentState {
//   const PackageAsmtRefreshedPkgDataState();
// }

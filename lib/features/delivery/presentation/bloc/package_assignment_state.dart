import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/transfered_shipper_info_response.dart';

abstract class PackageAssignmentState {
  const PackageAssignmentState();
}

class PackageAssignmentInitState extends PackageAssignmentState {
  const PackageAssignmentInitState();
}

class PackageAsmtIncomingAssignedState extends PackageAssignmentState {
  final AssignedPackage pkg;

  PackageAsmtIncomingAssignedState(this.pkg);
}

class PackageAsmtAcceptedState extends PackageAssignmentState {
  final Resource pkg;

  const PackageAsmtAcceptedState(this.pkg);
}

class PackageAsmtRejectedState extends PackageAssignmentState {
  // final AssignedPackage pkg;

  const PackageAsmtRejectedState();
}

/// Túi hàng đã được chấp nhận phân công cho bạn
class PackageAsmtSelectedState extends PackageAssignmentState {
  final String packageId;
  const PackageAsmtSelectedState(this.packageId);
}

/// Túi hàng đã được phân công cho người khác
class PackageAsmtNotSelectedState extends PackageAssignmentState {
  const PackageAsmtNotSelectedState();
}

class PackageAsmtHasRequiredTaskState extends PackageAssignmentState {
  final String packageId;

  const PackageAsmtHasRequiredTaskState(this.packageId);
}

class PackageAsmtTimeOutState extends PackageAssignmentState {
  final AssignedPackage pkg;
  final bool isAllTimeOut;

  PackageAsmtTimeOutState(this.pkg, {this.isAllTimeOut = false});
}

/// Xử lí trạng thái của túi hàng đang còn tồn tại của shipper
class PackageAsmtGetIncompletedPkgState extends PackageAssignmentState {
  final Resource<ExistedPackageResponse> packageExists;

  PackageAsmtGetIncompletedPkgState(this.packageExists);
}

class PackageAsmtActiveStatusChangedState extends PackageAssignmentState {
  final bool isActive;

  const PackageAsmtActiveStatusChangedState({required this.isActive});
}

class PackageAsmtResetState extends PackageAssignmentState {
  const PackageAsmtResetState();
}

class PackageAsmtGetTransferedShipperInfoState extends PackageAssignmentState {
  final Resource<TransferedShipperInfo> resource;

  const PackageAsmtGetTransferedShipperInfoState(this.resource);
}

class PackageAsmtRefreshedPkgDataState extends PackageAssignmentState {
  const PackageAsmtRefreshedPkgDataState();
}

import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/existed_package_response.dart';

abstract class PackageAssignmentEvent {
  const PackageAssignmentEvent();
}

class PackageAsmtIncomingAssignedEvent extends PackageAssignmentEvent {
  final AssignedPackage pkg;

  PackageAsmtIncomingAssignedEvent(this.pkg);
}

class PackageAsmtAcceptEvent extends PackageAssignmentEvent {
  final AssignedPackage pkg;

  const PackageAsmtAcceptEvent(this.pkg);
}

class PackageAsmtRejectEvent extends PackageAssignmentEvent {
  final AssignedPackage pkg;

  const PackageAsmtRejectEvent(this.pkg);
}

class PackageAsmtSelectedEvent extends PackageAssignmentEvent {
  final String packageId;

  PackageAsmtSelectedEvent(this.packageId);
}

class PackageAsmtNotSelectedEvent extends PackageAssignmentEvent {
  const PackageAsmtNotSelectedEvent();
}

class PackageAsmtHasRequiredTaskEvent extends PackageAssignmentEvent {
  final String packageId;

  PackageAsmtHasRequiredTaskEvent(this.packageId);
}

class PackageAsmtTimeOutEvent extends PackageAssignmentEvent {
  final AssignedPackage pkg;

  PackageAsmtTimeOutEvent(this.pkg);
}

class PackageAsmtGetIncompletedPkgEvent extends PackageAssignmentEvent {
  const PackageAsmtGetIncompletedPkgEvent();
}

class PackageAsmtActiveStatusChangeEvent extends PackageAssignmentEvent {
  final bool isActive;

  const PackageAsmtActiveStatusChangeEvent(this.isActive);
}

class PackageAsmtContinueIncompletedPkgEvent extends PackageAssignmentEvent {
  final ExistedPackageResponse packageDataExists;

  const PackageAsmtContinueIncompletedPkgEvent(this.packageDataExists);
}

class PackageAsmtResetEvent extends PackageAssignmentEvent {
  const PackageAsmtResetEvent();
}

class PackageAsmtGetTransferedShipperInfoEvent extends PackageAssignmentEvent {
  const PackageAsmtGetTransferedShipperInfoEvent();
}

class PackageAsmtRefreshPkgDataEvent extends PackageAssignmentEvent {
  const PackageAsmtRefreshPkgDataEvent();
}

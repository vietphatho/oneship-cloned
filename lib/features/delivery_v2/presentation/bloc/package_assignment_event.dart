import 'package:oneship_mobile/features/delivery_v2/domain/entities/assigned_package_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/existed_package_entity.dart';

abstract class PackageAssignmentEvent {
  const PackageAssignmentEvent();
}

class PackageAsmtIncomingAssignedEvent extends PackageAssignmentEvent {
  final AssignedPackageEntity pkg;

  PackageAsmtIncomingAssignedEvent(this.pkg);
}

class PackageAsmtAcceptEvent extends PackageAssignmentEvent {
  final AssignedPackageEntity pkg;

  const PackageAsmtAcceptEvent(this.pkg);
}

class PackageAsmtRejectEvent extends PackageAssignmentEvent {
  final AssignedPackageEntity pkg;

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
  final AssignedPackageEntity pkg;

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
  final ExistedPackageEntity packageDataExists;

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

// import 'dart:async';

// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:injectable/injectable.dart';
// import 'package:oneship_mobile/core/base/base_import_components.dart';
// import 'package:oneship_mobile/core/base/resource.dart';
// import 'package:oneship_mobile/core/constants/constant.dart';
// import 'package:oneship_mobile/core/constants/result.dart';
// import 'package:oneship_mobile/core/services/socket_service.dart';
// import 'package:oneship_mobile/core/utils/app_logger.dart';
// import 'package:oneship_mobile/di/injection_container.dart';
// import 'package:oneship_mobile/features/delivery_v2/data/models/response/assigned_package.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';
// import 'package:oneship_mobile/features/delivery_v2/presentation/bloc/package_assignment_event.dart';
// import 'package:oneship_mobile/features/delivery_v2/presentation/bloc/package_assignment_state.dart';
// import 'package:oneship_mobile/features/home/presentation/views/incoming_packages_receving_dialog.dart';

// @lazySingleton
// class PackageAssignmentBloc
//     extends Bloc<PackageAssignmentEvent, PackageAssignmentState> {
//   PackageAssignmentBloc(this._repository)
//     : super(
//         PackageAssignmentState(
//           isApprovedPkgResource: Resource.loading(),
//           holdingPkgResource: Resource.loading(),
//           existedPkgResource: Resource.loading(),
//           transferedShipperInfoResource: Resource.loading(),
//         ),
//       ) {
//     on<PackageAsmtIncomingAssignedEvent>(_onPackageAssignedEvent);
//     on<PackageAsmtAcceptEvent>(_onPackageAcceptedEvent);
//     on<PackageAsmtRejectEvent>(_onPackageRejectedEvent);
//     on<PackageAsmtSelectedEvent>(_onPackageSelectedEvent);
//     on<PackageAsmtNotSelectedEvent>(_onPackageNotSelectedEvent);
//     on<PackageAsmtHasRequiredTaskEvent>(_onHasRequiredTaskEvent);
//     on<PackageAsmtTimeOutEvent>(_onPackageTimeOutEvent);
//     on<PackageAsmtGetIncompletedPkgEvent>(_onGetIncompletedPkgEvent);
//     on<PackageAsmtActiveStatusChangeEvent>(_onActiveStatusChangedEvent);
//     on<PackageAsmtResetEvent>(_onResetEvent);
//     on<PackageAsmtGetTransferedShipperInfoEvent>(
//       _onGetTransferedShipperInfoEvent,
//     );
//     on<PackageAsmtRefreshPkgDataEvent>(_onRefreshPkgDataEvent);
//   }

//   final DeliveryRepository _repository;

//   final SocketService _socketService = getIt<SocketService>();
//   SocketService get socketService => _socketService;

//   StreamSubscription? _socketSubscription;

//   /// Assigned packages from shops
//   // final List<AssignedPackage> _availableAssignedPkgs = [];
//   // List<AssignedPackage> get availableAssignedPkgs => _availableAssignedPkgs;
//   // final Set<String> _assignedPackageIds = {};
//   DateTime? _lastAssignedPackageTime;

//   // bool _isProgressAssigned = false;
//   // bool get isProgressAssigned => _isProgressAssigned;

//   // /// Current progressing package
//   // AssignedPackage? _currentPackage;
//   // AssignedPackage? get currentPackage => _currentPackage;

//   FutureOr<void> _onPackageAssignedEvent(
//     PackageAsmtIncomingAssignedEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) async {
//     if (IncomingPackagesRecevingDialog.isShowing &&
//         state.availableIncomingPkgs.isEmpty) {
//       await Future.delayed(Durations.short1);
//     }

//     final id = event.pkg.id;
//     final DateTime now = DateTime.now();
//     var diff = now.difference(_lastAssignedPackageTime ?? now);
//     bool canAssigned =
//         (diff.inSeconds >= Constant.timeoutInSeconds) ||
//         !_assignedPackageIds.contains(id);

//     if (id != null && canAssigned) {
//       _availableAssignedPkgs.add(event.pkg);
//       _assignedPackageIds.add(id);
//       _lastAssignedPackageTime = now;
//       emit(state.copyWith(availableIncomingPkgs: [...event.pkg]));
//     }
//   }

//   FutureOr<void> _onPackageAcceptedEvent(
//     PackageAsmtAcceptEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) async {
//     emit(PackageAsmtAcceptedState(Resource.loading()));
//     final response = await _repository.acceptPackage(event.pkg.id!);
//     AppLogger().log("get package", detail: event.pkg.id);
//     if (response.state == Result.success) {
//       _isProgressAssigned = true;
//       _currentPackage = event.pkg;
//     }
//     _availableAssignedPkgs.clear();
//     emit(PackageAsmtAcceptedState(response));
//   }

//   FutureOr<void> _onPackageRejectedEvent(
//     PackageAsmtRejectEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) async {
//     await _repository.rejectPackage(event.pkg.id!);

//     AppLogger().log("reject package", detail: event.pkg.id);
//     final id = event.pkg.id;
//     _availableAssignedPkgs.removeWhere((e) => e.id == id);
//     _assignedPackageIds.remove(id);

//     emit(const PackageAsmtRejectedState());
//   }

//   FutureOr<void> _onPackageSelectedEvent(
//     PackageAsmtSelectedEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) {
//     _isProgressAssigned = false;
//     emit(PackageAsmtSelectedState(event.packageId));
//   }

//   FutureOr<void> _onPackageNotSelectedEvent(
//     PackageAsmtNotSelectedEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) {
//     _isProgressAssigned = false;
//     emit(const PackageAsmtNotSelectedState());
//   }

//   FutureOr<void> _onHasRequiredTaskEvent(
//     PackageAsmtHasRequiredTaskEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) {
//     emit(PackageAsmtHasRequiredTaskState(event.packageId));
//   }

//   FutureOr<void> _onPackageTimeOutEvent(
//     PackageAsmtTimeOutEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) {
//     final id = event.pkg.id;
//     _availableAssignedPkgs.removeWhere((e) => e.id == id);
//     _assignedPackageIds.remove(id);

//     AppLogger().log("package time out", detail: event.pkg.id);
//     AppLogger().log("remain", detail: _availableAssignedPkgs.length);
//     emit(
//       PackageAsmtTimeOutState(
//         event.pkg,
//         isAllTimeOut: _availableAssignedPkgs.isEmpty,
//       ),
//     );
//   }

//   FutureOr<void> _onGetIncompletedPkgEvent(
//     PackageAsmtGetIncompletedPkgEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) async {
//     final response = await _repository.getShipperActivePackage();

//     if (response.state == Result.error) {
//       final otherResponse = await _repository.getTransferedShipperInfo();
//       emit(PackageAsmtGetTransferedShipperInfoState(otherResponse));
//       return;
//     }

//     final data = response.data?.data;
//     if (data == null || data.isEmpty) {
//       connectSocket();
//       return;
//     }

//     emit(PackageAsmtGetIncompletedPkgState(response));
//   }

//   FutureOr<void> _onActiveStatusChangedEvent(
//     PackageAsmtActiveStatusChangeEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) {
//     emit(PackageAsmtActiveStatusChangedState(isActive: event.isActive));
//   }

//   FutureOr<void> _onGetTransferedShipperInfoEvent(
//     PackageAsmtGetTransferedShipperInfoEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) async {
//     emit(PackageAsmtGetTransferedShipperInfoState(Resource.loading()));
//     final response = await _repository.getTransferedShipperInfo();
//     emit(PackageAsmtGetTransferedShipperInfoState(response));
//   }

//   FutureOr<void> _onResetEvent(
//     PackageAsmtResetEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) {
//     _currentPackage = null;
//     _clearAvailablePkgs();
//     disconnectSocket();
//     _changeActiveStatus(false);
//     emit(const PackageAsmtResetState());
//   }

//   FutureOr<void> _onRefreshPkgDataEvent(
//     PackageAsmtRefreshPkgDataEvent event,
//     Emitter<PackageAssignmentState> emit,
//   ) {
//     emit(const PackageAsmtRefreshedPkgDataState());
//   }

//   ////

//   void _changeActiveStatus(bool isActive) {
//     add(PackageAsmtActiveStatusChangeEvent(isActive));
//   }

//   void _listenSocketStream() {
//     _socketSubscription?.cancel();
//     _socketSubscription = _socketService.stream.listen((message) {
//       switch (message.event) {
//         case SocketEvent.pkgAssigned:
//           if (state.isApprovedPkgResource.state == Result.loading) return;
//           if (_availableAssignedPkgs.length <
//               Constant.maxReceivingAssignedPkgs) {
//             AppLogger().log("assigned package socket", detail: message.data);
//             final package = AssignedPackage.fromJson(message.data);
//             add(PackageAsmtIncomingAssignedEvent(package));
//           } else {
//             AppLogger().log(
//               "assigned package socket",
//               detail: "not added in list",
//             );
//           }
//           break;
//         case SocketEvent.pkgSelected:
//           try {
//             AppLogger().log("shipper selected socket", detail: message.data);
//             final _pkg = AssignedPackage.fromJson(message.data);
//             if (_pkg.id == null) return;

//             _currentPackage = _pkg;
//             if (_pkg.isMandatory) {
//               add(PackageAsmtHasRequiredTaskEvent(_pkg.id!));
//             } else {
//               add(PackageAsmtSelectedEvent(_pkg.id!));
//             }
//           } catch (e) {
//             print(e);
//           }
//           break;
//         case SocketEvent.pkgNotSelected:
//           if (!_isProgressAssigned) return;
//           AppLogger().log("shipper not selected socket");
//           add(const PackageAsmtNotSelectedEvent());
//           break;
//         case SocketEvent.transferTakeOverAssigned:
//           AppLogger().log("sos assigned", detail: message.data);
//           add(const PackageAsmtGetTransferedShipperInfoEvent());
//           break;
//         case SocketEvent.pkgRecalculated:
//           AppLogger().log("refresh pkg data", detail: message.data);
//           add(const PackageAsmtRefreshPkgDataEvent());
//           break;
//       }
//     });
//   }

//   void _clearAvailablePkgs() => _availableAssignedPkgs.clear();

//   ///

//   void connectSocket() async {
//     await _socketService.connect();
//     _listenSocketStream();
//     _changeActiveStatus(true);
//     AppLogger().log("🔌 connect socket");
//   }

//   void disconnectSocket() {
//     _socketSubscription?.cancel();
//     _socketSubscription = null;
//     _socketService.disconnect();
//     _clearAvailablePkgs();
//     AppLogger().log("🔌 disconnect socket");
//   }

//   void rejectAllAssignedPackages() {
//     for (var package in List<AssignedPackage>.from(_availableAssignedPkgs)) {
//       rejectAssignedPackage(package);
//     }
//     _assignedPackageIds.clear();
//   }

//   void rejectAssignedPackage(AssignedPackage package) {
//     add(PackageAsmtRejectEvent(package));
//   }

//   void acceptAssignedPackage(AssignedPackage package) {
//     add(PackageAsmtAcceptEvent(package));
//   }

//   void notifyPkgSelected(String packageId) {
//     if (_isProgressAssigned) {
//       add(PackageAsmtSelectedEvent(packageId));
//     }
//   }

//   void notifyPkgNotSelected() {
//     if (_isProgressAssigned) {
//       add(const PackageAsmtNotSelectedEvent());
//     }
//   }

//   void onAssignedPackageTimeOut(AssignedPackage package) {
//     add(PackageAsmtTimeOutEvent(package));
//   }

//   void showIncomingAssignedPackage(AssignedPackage package) {
//     bool isExisted = _availableAssignedPkgs.any((pkg) => pkg.id == package.id);
//     if (!isExisted) {
//       add(PackageAsmtIncomingAssignedEvent(package));
//     }
//   }

//   void checkIncompletedPkg() {
//     add(const PackageAsmtGetIncompletedPkgEvent());
//   }

//   void reset() {
//     add(const PackageAsmtResetEvent());
//   }
// }

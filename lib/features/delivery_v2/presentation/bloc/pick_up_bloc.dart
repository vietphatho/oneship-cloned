// import 'dart:async';

// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:injectable/injectable.dart';
// import 'package:oneship_mobile/core/base/resource.dart';
// import 'package:oneship_mobile/core/constants/result.dart';
// import 'package:oneship_mobile/features/delivery_v2/data/enum.dart';
// import 'package:oneship_mobile/features/delivery_v2/data/models/request/get_routing_request.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/confirm_arrived_at_shop_use_case.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/confirm_full_quantity_use_case.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/confirm_pick_up_use_case.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/get_current_location_use_case.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/get_orders_info_from_package_use_case.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/get_routing_use_case.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/scan_order_use_case.dart';
// import 'package:oneship_mobile/features/delivery_v2/domain/use_cases/start_pick_up_use_case.dart';
// import 'package:oneship_mobile/features/delivery_v2/presentation/bloc/pick_up_event.dart';
// import 'package:oneship_mobile/features/delivery_v2/presentation/bloc/pick_up_state.dart';

// @lazySingleton
// class PickUpBloc extends Bloc<PickUpEvent, PickUpState> {
//   final StartPickUpUseCase _startPickUpUseCase;
//   final ConfirmArrivedAtShopUseCase _confirmArrivedAtShopUseCase;
//   final ScanOrderUseCase _scanOrderUseCase;
//   final ConfirmFullQuantityUseCase _confirmFullQuantityUseCase;
//   final ConfirmPickUpUseCase _confirmPickUpUseCase;
//   final GetOrdersInfoFromPackageUseCase _getOrdersInfoFromPackageUseCase;
//   final GetRoutingUseCase _getRoutingUseCase;
//   final GetCurrentLocationUseCase _getCurrentLocationUseCase;

//   PickUpBloc(
//     this._startPickUpUseCase,
//     this._confirmArrivedAtShopUseCase,
//     this._scanOrderUseCase,
//     this._confirmFullQuantityUseCase,
//     this._confirmPickUpUseCase,
//     this._getOrdersInfoFromPackageUseCase,
//     this._getRoutingUseCase,
//     this._getCurrentLocationUseCase,
//   ) : super(const PickUpState()) {
//     on<PickUpStarted>(_onPickUpStarted);
//     on<PickUpArrivedAtShop>(_onArrivedAtShop);
//     on<PickUpOrderScanned>(_onOrderScanned);
//     on<PickUpAllOrdersConfirmed>(_onAllOrdersConfirmed);
//     on<PickUpCompleted>(_onPickUpCompleted);
//     on<PickUpRouteRequested>(_onRouteRequested);
//     on<PickUpLocationUpdated>(_onLocationUpdated);
//     on<PickUpReset>(_onReset);
//   }

//   Future<void> _onPickUpStarted(
//     PickUpStarted event,
//     Emitter<PickUpState> emit,
//   ) async {
//     emit(
//       state.copyWith(
//         isProcessing: true,
//         lastAction: PickUpAction.startPickUp,
//         errorMessage: null,
//       ),
//     );

//     final location = await _getCurrentLocationUseCase.get();
//     if (location == null) {
//       emit(
//         state.copyWith(
//           isProcessing: false,
//           errorMessage: 'cannot_get_current_location',
//         ),
//       );
//       return;
//     }

//     final currentCoordinates = CoordinatesEntity(
//       latitude: location.latitude,
//       longitude: location.longitude,
//     );

//     final pickUpResponse = await _startPickUpUseCase(
//       event.packageId,
//       coordinates: currentCoordinates,
//     );

//     if (pickUpResponse.state != Result.success) {
//       emit(state.copyWith(isProcessing: false, actionResult: pickUpResponse));
//       return;
//     }

//     final ordersResponse = await _getOrdersInfoFromPackageUseCase(
//       event.packageId,
//     );

//     final routingRequest = GetRoutingRequest.fromCoordinates(
//       origin: currentCoordinates,
//       destination: event.shopCoordinates,
//     );
//     final routingResponse = await _getRoutingUseCase(routingRequest);

//     final routePoints =
//         routingResponse.data?.points?.coordinates
//             .map(
//               (e) => CoordinatesEntity(
//                 latitude: e.lastOrNull,
//                 longitude: e.firstOrNull,
//               ),
//             )
//             .toList() ??
//         [];

//     emit(
//       state.copyWith(
//         isProcessing: false,
//         actionResult: pickUpResponse,
//         packageId: event.packageId,
//         packageStatus: PackageStatus.pickup,
//         orders: ordersResponse.data ?? [],
//         currentLocation: currentCoordinates,
//         shopCoordinates: event.shopCoordinates,
//         navigationDestination: event.shopCoordinates,
//         routePoints: routePoints,
//       ),
//     );
//   }

//   Future<void> _onArrivedAtShop(
//     PickUpArrivedAtShop event,
//     Emitter<PickUpState> emit,
//   ) async {
//     emit(
//       state.copyWith(
//         isProcessing: true,
//         lastAction: PickUpAction.arrivedAtShop,
//         errorMessage: null,
//       ),
//     );

//     final location = await _getCurrentLocationUseCase.get();
//     if (location == null) {
//       emit(
//         state.copyWith(
//           isProcessing: false,
//           errorMessage: 'cannot_get_current_location',
//         ),
//       );
//       return;
//     }

//     final coordinates = CoordinatesEntity(
//       latitude: location.latitude,
//       longitude: location.longitude,
//     );

//     final response = await _confirmArrivedAtShopUseCase(
//       state.packageId!,
//       coordinates: coordinates,
//     );

//     if (response.state == Result.success) {
//       emit(
//         state.copyWith(
//           isProcessing: false,
//           actionResult: response,
//           packageStatus: PackageStatus.arrivedShop,
//         ),
//       );
//     } else {
//       emit(state.copyWith(isProcessing: false, actionResult: response));
//     }
//   }

//   Future<void> _onOrderScanned(
//     PickUpOrderScanned event,
//     Emitter<PickUpState> emit,
//   ) async {
//     emit(
//       state.copyWith(
//         isProcessing: true,
//         lastAction: PickUpAction.orderScanned,
//         errorMessage: null,
//       ),
//     );

//     final response = await _scanOrderUseCase(
//       packageId: state.packageId!,
//       trackingCode: event.trackingCode,
//     );

//     if (response.state == Result.success) {
//       final ordersResponse = await _getOrdersInfoFromPackageUseCase(
//         state.packageId!,
//       );
//       emit(
//         state.copyWith(
//           isProcessing: false,
//           actionResult: response,
//           orders: ordersResponse.data ?? [],
//         ),
//       );
//     } else {
//       emit(state.copyWith(isProcessing: false, actionResult: response));
//     }
//   }

//   Future<void> _onAllOrdersConfirmed(
//     PickUpAllOrdersConfirmed event,
//     Emitter<PickUpState> emit,
//   ) async {
//     emit(
//       state.copyWith(
//         isProcessing: true,
//         lastAction: PickUpAction.allOrdersConfirmed,
//         errorMessage: null,
//       ),
//     );

//     final response = await _confirmFullQuantityUseCase(state.packageId!);

//     if (response.state == Result.success) {
//       emit(
//         state.copyWith(
//           isProcessing: false,
//           actionResult: response,
//           packageStatus: PackageStatus.confirmedQuantity,
//         ),
//       );
//     } else {
//       emit(state.copyWith(isProcessing: false, actionResult: response));
//     }
//   }

//   Future<void> _onPickUpCompleted(
//     PickUpCompleted event,
//     Emitter<PickUpState> emit,
//   ) async {
//     emit(
//       state.copyWith(
//         isProcessing: true,
//         lastAction: PickUpAction.pickUpCompleted,
//         errorMessage: null,
//       ),
//     );

//     final response = await _confirmPickUpUseCase(
//       state.packageId!,
//       imgs: event.pickUpImages,
//     );

//     if (response.state == Result.success) {
//       emit(
//         state.copyWith(
//           isProcessing: false,
//           actionResult: response,
//           packageStatus: PackageStatus.completedPickup,
//         ),
//       );
//     } else {
//       emit(state.copyWith(isProcessing: false, actionResult: response));
//     }
//   }

//   Future<void> _onRouteRequested(
//     PickUpRouteRequested event,
//     Emitter<PickUpState> emit,
//   ) async {
//     emit(
//       state.copyWith(
//         isProcessing: true,
//         lastAction: PickUpAction.routeRequested,
//         errorMessage: null,
//       ),
//     );

//     final currentLoc = state.currentLocation;
//     if (currentLoc == null) {
//       emit(
//         state.copyWith(
//           isProcessing: false,
//           errorMessage: 'cannot_get_current_location',
//         ),
//       );
//       return;
//     }

//     final request = GetRoutingRequest.fromCoordinates(
//       origin: currentLoc,
//       destination: event.destination,
//     );

//     final response = await _getRoutingUseCase(request);

//     if (response.state == Result.success && response.data != null) {
//       emit(
//         state.copyWith(
//           isProcessing: false,
//           actionResult: response,
//           navigationDestination: event.destination,
//           routePoints:
//               response.data!.points?.coordinates
//                   .map(
//                     (e) => CoordinatesEntity(
//                       latitude: e.lastOrNull,
//                       longitude: e.firstOrNull,
//                     ),
//                   )
//                   .toList() ??
//               [],
//         ),
//       );
//     } else {
//       emit(state.copyWith(isProcessing: false, actionResult: response));
//     }
//   }

//   void _onLocationUpdated(
//     PickUpLocationUpdated event,
//     Emitter<PickUpState> emit,
//   ) {
//     emit(state.copyWith(currentLocation: event.location));
//   }

//   void _onReset(PickUpReset event, Emitter<PickUpState> emit) {
//     emit(const PickUpState());
//   }
// }

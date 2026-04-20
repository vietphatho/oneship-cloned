import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_general_information_response.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_rating_detail_response.dart';
import 'package:oneship_mobile/features/home/data/repository/home_repository.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/general_information_event.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/general_information_state.dart';

@lazySingleton
class GeneralInformationBloc
    extends Bloc<GeneralInformationEvent, GeneralInformationState> {
  GeneralInformationBloc(this._homeRepository)
    : super(GeneralInformationInitialState(Resource.loading())) {
    on<GeneralInformationFetchingEvent>(_onGeneralInfoFetched);
    on<GeneralInformationFetchRatingEvent>(_onRatingDetailFetched);
  }

  final HomeRepository _homeRepository;

  ShipperGeneralInformationResponse? _generalInformation;
  ShipperGeneralInformationResponse? get generalInformation =>
      _generalInformation;

  ShipperRatingDetailResponse? _ratingDetail;
  ShipperRatingDetailResponse? get ratingDetail => _ratingDetail;

  double _totalDistance = 0;
  String get totalDistance => StringUtils.formatDistance(_totalDistance);

  int _totalActiveTime = 0;
  String get totalActiveTime {
    var dur = DateTimeUtils.durationFromHoursDouble(_totalActiveTime / 3600);
    if (dur == Duration.zero) {
      return "--";
    } else {
      return "${dur.inHours} ${"hour".tr()}"
          " ${dur.inMinutes.remainder(60)} ${"minute".tr()}";
    }
  }

  String get totalOrders =>
      _generalInformation?.totalDeliveredOrders != null
          ? "${_generalInformation?.totalDeliveredOrders} ${"orders".tr()}"
          : "--";
  String get totalIncome => StringUtils.formatCurrency(
    _generalInformation?.totalShippingFee ?? 0,
    withUnit: true,
  );
  // String get totalActiveTime {
  //   var dur = DateTimeUtils.durationFromHoursDouble(
  //     _generalInformation?.totalActiveHours ?? 0,
  //   );
  //   if (dur == Duration.zero) {
  //     return "--";
  //   } else {
  //     return "${dur.inHours} ${"hour".tr()}"
  //         " ${dur.inMinutes.remainder(60)} ${"minute".tr()}";
  //   }
  // }

  FutureOr<void> _onGeneralInfoFetched(
    GeneralInformationFetchingEvent event,
    Emitter<GeneralInformationState> emit,
  ) async {
    emit(GeneralInformationInitialState(Resource.loading()));
    final response = await _homeRepository.getShipperGeneralInformation();
    _generalInformation = response.data;

    _totalDistance = await _homeRepository.getTotalDistance();
    _totalActiveTime = await _homeRepository.getTotalActiveTime();
    emit(GeneralInformationInitialState(response));
  }

  FutureOr<void> _onRatingDetailFetched(
    GeneralInformationFetchRatingEvent event,
    Emitter<GeneralInformationState> emit,
  ) async {
    emit(GeneralInformationFetchRatingState(Resource.loading()));
    final response = await _homeRepository.getShipperRatingDetail();
    _ratingDetail = response.data;
    emit(GeneralInformationFetchRatingState(response));
  }

  void init() {
    add(const GeneralInformationFetchingEvent());
    add(const GeneralInformationFetchRatingEvent());
  }
}

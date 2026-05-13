import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/features/map/domain/use_cases/focus_destination_use_case.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_event.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc(this._focusDestinationUseCase) : super(MapState()) {
    on<FocusToMyLocation>(_onFocusToMyLocationEvent);
    on<SetMapCtrlEvent>(_onSetMapCtrl);
  }

  final FocusDestinationUseCase _focusDestinationUseCase;

  FutureOr<void> _onFocusToMyLocationEvent(
    FocusToMyLocation event,
    Emitter<MapState> emit,
  ) {
    // emit(state.copyWith(mapAction: MapActionType.focusMyLocation));
    // emit(state.copyWith(mapAction: MapActionType.none));
    if (state.mapCtrl != null) {
      _focusDestinationUseCase.call(
        mapCtrl: state.mapCtrl!,
        desCoor: event.myLocation,
        bearing: event.bearing,
      );
    }
  }

  FutureOr<void> _onSetMapCtrl(SetMapCtrlEvent event, Emitter<MapState> emit) {
    emit(state.copyWith(mapCtrl: event.mapCtrl));
  }

  void updateTrackingCameraPosition({required bool isEnable}) {
    add(UpdateTrackingCameraPositionEvent(isEnable: isEnable));
  }

  void setMapCtrl(VietmapController mapCtrl) {
    add(SetMapCtrlEvent(mapCtrl));
  }

  void focusMyLocation({
    required LatLng myLocation,
    double bearing = 0.0,
    double tilt = 0.0,
  }) {
    add(FocusToMyLocation(myLocation: myLocation, bearing: bearing));
  }
}

import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/image_handler.dart';
import 'package:oneship_mobile/features/home/data/repository/sos_repository.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/sos_event.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/sos_state.dart';

@lazySingleton
class SosBloc extends Bloc<SosEvent, SosState> {
  SosBloc(this._repository) : super(const SosInitState()) {
    on<SosTakePhotoEvent>(_onTakePhotoEvent);
    on<SosRemovePhotoEvent>(_onRemovePhotoEvent);
    on<SosRaiseTicketEvent>(_onRaisedTicketEvent);
    on<SosErrorEvent>(_onError);
  }

  final SosRepository _repository;

  List<File> _images = [];
  List<File> get images => _images;

  FutureOr<void> _onTakePhotoEvent(
    SosTakePhotoEvent event,
    Emitter<SosState> emit,
  ) async {
    final originalFile = File(event.path);
    final file =
        (await ImageHandler.compressImage(originalFile)) ?? originalFile;
    _images.add(file);
    emit(SosPhotosChangedState(_images));
  }

  FutureOr<void> _onRemovePhotoEvent(
    SosRemovePhotoEvent event,
    Emitter<SosState> emit,
  ) {
    _images.remove(event.file);
    emit(SosPhotosChangedState(_images));
  }

  FutureOr<void> _onRaisedTicketEvent(
    SosRaiseTicketEvent event,
    Emitter<SosState> emit,
  ) async {
    emit(SosRaisedTicketState(Resource.loading()));
    final response = await _repository.createTransferRequest(_images);
    emit(SosRaisedTicketState(response));
  }

  FutureOr<void> _onError(SosErrorEvent event, Emitter<SosState> emit) {
    emit(SosErrorState(event.message));
  }

  void takePhoto(String path) {
    if (_images.length >= Constant.maxPhotoSos) {
      add(
        SosErrorEvent(
          "limit_sos_photo".tr(args: [Constant.maxPhotoSos.toString()]),
        ),
      );
      return;
    }
    add(SosTakePhotoEvent(path));
  }

  void removePhoto(File file) {
    add(SosRemovePhotoEvent(file));
  }

  void submitTicket() {
    if (_images.isEmpty) {
      add(SosErrorEvent("please_take_photo"));
      return;
    }
    add(const SosRaiseTicketEvent());
  }

  void reset() {
    _images.clear();
  }
}

import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/image_handler.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/pickup_order_images_event.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/pickup_order_images_state.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class PickupOrderImagesBloc
    extends Bloc<PickupOrderImagesEvent, PickupOrderImagesState> {
  PickupOrderImagesBloc() : super(const PickupOrderImagesChangedState([])) {
    on<PickupOrderImagesAddEvent>(_onAddImage);
    on<PickupOrderImagesRemoveEvent>(_onRemoveImg);
  }

  final List<String> _images = [];
  List<String> get images => _images;

  FutureOr<void> _onAddImage(
    PickupOrderImagesAddEvent event,
    Emitter<PickupOrderImagesState> emit,
  ) {
    _images.add(event.path);
    emit(PickupOrderImagesChangedState(_images));
  }

  FutureOr<void> _onRemoveImg(
    PickupOrderImagesRemoveEvent event,
    Emitter<PickupOrderImagesState> emit,
  ) {
    _images.removeWhere((path) => path == event.path);
    File(event.path).delete();
    emit(PickupOrderImagesChangedState(_images));
  }

  //

  void addImg(
    String path, {
    String? trackingCode,
    LatLng? location,
    String? shopAddress,
    String? receiverName,
  }) async {
    DateFormat dateFormat = DateFormat(Constant.defaultDateTimeFormat);
    File? embededImage = await ImageHandler.addInfoToImage(
      imageFile: File(path),
      info: [
        "$trackingCode",
        receiverName ?? "",
        "$shopAddress",
        "${location?.latitude.toStringAsFixed(4)}, ${location?.longitude.toStringAsFixed(4)}",
        dateFormat.format(DateTime.now()),
      ],
    );

    if (embededImage != null) {
      File(path).delete();
      add(PickupOrderImagesAddEvent(embededImage.path));
    } else {
      add(PickupOrderImagesAddEvent(path));
    }
  }

  void removeImg(String path) {
    add(PickupOrderImagesRemoveEvent(path));
  }
}

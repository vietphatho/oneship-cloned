import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/utils/image_handler.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@lazySingleton
class CreateDeliveryMarkerUseCase {
  CreateDeliveryMarkerUseCase();

  Future<Symbol> call({
    required VietmapController mapCtrl,
    required int index,
    required LatLng geometry,
  }) async {
    final bytes = await ImageHandler.createNumberMarker(number: index + 1);
    await mapCtrl.addImage("destination_$index", bytes);
    return await mapCtrl.addSymbol(
      SymbolOptions(
        geometry: geometry,
        iconImage: "destination_$index",
        iconSize: 0.25,
      ),
    );
  }
}

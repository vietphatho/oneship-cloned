import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class ConfirmArrivedAtShopUseCase {
  final DeliveryRepository _repository;

  ConfirmArrivedAtShopUseCase(this._repository);

  Future<Resource> call(String packageId, {required CoordinatesEntity coordinates}) {
    return _repository.confirmArrivedAtShop(packageId, coordinates: coordinates);
  }
}

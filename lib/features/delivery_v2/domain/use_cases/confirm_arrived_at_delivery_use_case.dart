import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/coordinates_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class ConfirmArrivedAtDeliveryUseCase {
  final DeliveryRepository _repository;

  ConfirmArrivedAtDeliveryUseCase(this._repository);

  Future<Resource> call({
    required String packageId,
    required String orderId,
    required CoordinatesEntity coordinates,
  }) {
    return _repository.confirmArrivedAtDelivery(
      packageId: packageId,
      orderId: orderId,
      coordinates: coordinates,
    );
  }
}

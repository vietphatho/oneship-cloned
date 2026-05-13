import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class TrackDeliveryCallingUseCase {
  final DeliveryRepository _repository;

  TrackDeliveryCallingUseCase(this._repository);

  Future<void> call({required String pkgId, required String ordId}) async {
    await _repository.trackDeliveryCalling(pkgId: pkgId, ordId: ordId);
  }
}

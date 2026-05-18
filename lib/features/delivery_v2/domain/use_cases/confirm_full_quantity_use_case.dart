import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class ConfirmFullQuantityUseCase {
  final DeliveryRepository _repository;

  ConfirmFullQuantityUseCase(this._repository);

  Future<Resource> call(String packageId) {
    return _repository.confirmFullQuantity(packageId);
  }
}

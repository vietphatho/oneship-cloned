import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class ConfirmPickUpUseCase {
  final DeliveryRepository _repository;

  ConfirmPickUpUseCase(this._repository);

  Future<Resource> call(String packageId, {required List<String> imgs}) {
    return _repository.confirmPickUp(packageId, imgs: imgs);
  }
}

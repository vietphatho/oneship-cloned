import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/existed_package_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class FetchExistedPackageUseCase {
  final DeliveryRepository _repository;

  FetchExistedPackageUseCase(this._repository);

  Future<Resource<ExistedPackageEntity>> call() {
    return _repository.fetchExistedPackage();
  }
}

import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery/domain/repository/delivery_repository.dart';

@lazySingleton
class DropPkgUseCase {
  final DeliveryRepository _repository;

  DropPkgUseCase(this._repository);

  Future<Resource> call(String pkgId) async {
    return _repository.dropPackage(pkgId);
  }
}

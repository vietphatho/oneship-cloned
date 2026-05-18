import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/transfered_shipper_info_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class GetTransferedShipperInfoUseCase {
  final DeliveryRepository _repository;

  GetTransferedShipperInfoUseCase(this._repository);

  Future<Resource<TransferedShipperInfoEntity>> call() {
    return _repository.getTransferedShipperInfo();
  }
}

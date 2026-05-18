import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/cancel_delivery_reason_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class GetDeliveryFailReasonUseCase {
  final DeliveryRepository _repository;

  GetDeliveryFailReasonUseCase(this._repository);

  Future<Resource<List<CancelDeliveryReasonEntity>>> call() {
    return _repository.getDeliveryFailReason();
  }
}

import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/request/confirm_complete_delivery_request.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class ConfirmCompleteDeliveryUseCase {
  final DeliveryRepository _repository;

  ConfirmCompleteDeliveryUseCase(this._repository);

  Future<Resource> call(ConfirmCompleteDeliveryRequest request) {
    return _repository.confirmCompleteDelivery(request);
  }
}

import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class GetFailedOrdersHistoryUseCase {
  final DeliveryRepository _repository;

  GetFailedOrdersHistoryUseCase(this._repository);

  Future<Resource> call(String userId) {
    return _repository.getFailedOrdersHistory(userId);
  }
}

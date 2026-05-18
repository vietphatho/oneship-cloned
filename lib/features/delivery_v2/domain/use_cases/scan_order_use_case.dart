import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class ScanOrderUseCase {
  final DeliveryRepository _repository;

  ScanOrderUseCase(this._repository);

  Future<Resource> call({
    required String packageId,
    required String trackingCode,
  }) {
    return _repository.scanOrder(
      packageId: packageId,
      trackingCode: trackingCode,
    );
  }
}

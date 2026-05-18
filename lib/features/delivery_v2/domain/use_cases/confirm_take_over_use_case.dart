import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class ConfirmTakeOverUseCase {
  final DeliveryRepository _repository;

  ConfirmTakeOverUseCase(this._repository);

  Future<Resource> call({required String transferId, required List<String> imgs}) {
    return _repository.confirmTakeOver(transferId: transferId, imgs: imgs);
  }
}

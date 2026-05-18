import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/scanning_ord_info_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class GetOrdersInfoFromPackageUseCase {
  final DeliveryRepository _repository;

  GetOrdersInfoFromPackageUseCase(this._repository);

  Future<Resource<List<ScanningOrdInfoEntity>>> call(
    String packageId, {
    String? orderSortOrder,
  }) {
    return _repository.getOrdersInfoFromPackage(
      packageId,
      orderSortOrder: orderSortOrder,
    );
  }
}

import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

@lazySingleton
class UpdateOrdShippingStatusUseCase {
  final DeliveryRepository _repository;

  UpdateOrdShippingStatusUseCase(this._repository);

  Future<Resource> call({
    required String pkgId,
    required String odrId,
    required OrderStatus? curOdrStatus,
  }) async {
    if (curOdrStatus == OrderStatus.packed) {
      return await _repository.updateShippingStatus(
        packageId: pkgId,
        orderId: odrId,
      );
    } else if (curOdrStatus != OrderStatus.shipping) {
      AppLogger().log(
        "cannot_update_shipping_status",
        detail: curOdrStatus?.enumFromServer,
      );
      return Future.value(
        Resource.error(
          "odr_status_cannot_progress".tr(
            args: [curOdrStatus?.enumFromServer ?? "-"],
          ),
          0,
        ),
      );
    }

    return Future.value(Resource.success(null));
  }
}

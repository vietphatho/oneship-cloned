import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/features/delivery/domain/repository/delivery_repository.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

@lazySingleton
class UpdateOdrShippingStatusUseCase {
  final DeliveryRepository _repository;

  UpdateOdrShippingStatusUseCase(this._repository);

  Future<Resource> call({
    required String pkgId,
    required String odrId,
    required OrderStatus? curOdrStatus,
  }) async {
    if (curOdrStatus == OrderStatus.packed) {
      return await _repository.updateShippingStatus(pkgId, odrId);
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

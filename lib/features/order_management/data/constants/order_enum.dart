import 'package:oneship_mobile/core/base/base_import_components.dart';

enum OrderStatus {
  pending,
  packed,
  shipping,
  delayed,
  delivered,
  returnInProgress,
  returned,
  canceled,
  deleted,
  allProgressing,
  unknown,
}

extension OrderStatusExt on OrderStatus {
  static const _mapValue = {
    OrderStatus.pending: "pending",
    OrderStatus.packed: "batched",
    OrderStatus.shipping: "shipping",
    OrderStatus.delayed: "delayed",
    OrderStatus.delivered: "delivered",
    OrderStatus.returnInProgress: "return_in_progress",
    OrderStatus.returned: "returned",
    OrderStatus.canceled: "cancelled",
    OrderStatus.deleted: "deleted",
    OrderStatus.allProgressing: "all_processing",
    OrderStatus.unknown: "",
  };

  static const _mapName = {
    OrderStatus.pending: "pending",
    OrderStatus.packed: "packed",
    OrderStatus.shipping: "shipping",
    OrderStatus.delayed: "delayed",
    OrderStatus.delivered: "delivered",
    OrderStatus.returnInProgress: "return_in_progress",
    OrderStatus.returned: "returned",
    OrderStatus.canceled: "canceled",
    OrderStatus.deleted: "deleted",
    OrderStatus.allProgressing: "all_processing",
    OrderStatus.unknown: "unknown",
  };

  static const _mapColor = {
    OrderStatus.pending: AppColors.warning,
    OrderStatus.packed: AppColors.info,
    OrderStatus.shipping: AppColors.info,
    OrderStatus.delayed: AppColors.warning,
    OrderStatus.delivered: AppColors.success,
    OrderStatus.returnInProgress: AppColors.warning,
    OrderStatus.returned: AppColors.warning,
    OrderStatus.canceled: AppColors.error,
    OrderStatus.deleted: AppColors.error,
    OrderStatus.allProgressing: AppColors.info,
    OrderStatus.unknown: AppColors.neutral5,
  };

  static const _mapIcon = {
    OrderStatus.pending: Icons.warning_rounded,
    OrderStatus.packed: Icons.web_stories_rounded,
    OrderStatus.shipping: Icons.timelapse,
    OrderStatus.delayed: Icons.warning_rounded,
    OrderStatus.delivered: Icons.check_rounded,
    OrderStatus.returnInProgress: Icons.web_stories_rounded,
    OrderStatus.returned: Icons.check_rounded,
    OrderStatus.canceled: Icons.cancel,
    OrderStatus.deleted: Icons.cancel,
    OrderStatus.allProgressing: Icons.web_stories_rounded,
    OrderStatus.unknown: Icons.warning_rounded,
  };

  String get enumFromServer => _mapValue[this]!;

  String get name => _mapName[this]!;

  Color get color => _mapColor[this]!;

  Color get backgroundColor => _mapColor[this]!.withAlpha(30);

  IconData get icon => _mapIcon[this]!;

  bool get isCancelledOrReturned {
    return this == OrderStatus.canceled ||
        this == OrderStatus.returned ||
        this == OrderStatus.delayed;
  }

  bool get isDelivered => this == OrderStatus.delivered;

  bool get isInDeliveryProcess {
    return this == OrderStatus.packed || this == OrderStatus.shipping;
  }

  bool get isCompletedOrder {
    return isCancelledOrReturned || isDelivered;
  }
}

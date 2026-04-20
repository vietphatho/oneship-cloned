enum PackageStatus {
  pending,
  assigned,
  pickup,
  arrivedShop,
  confirmedQuantity,
  completedPickup,
  delivering,
  arrivedDelivery,
  completedDelivery,
  completedOrder,
  handOverPending,
  removeOrdersPending,
}

extension PackageStatusExtension on PackageStatus {
  static const _mapValue = {
    PackageStatus.pending: "create",
    PackageStatus.assigned: "assigned",
    PackageStatus.pickup: "picked_up",
    PackageStatus.arrivedShop: "arrived_at_shop",
    PackageStatus.confirmedQuantity: "confirmed_quantity",
    PackageStatus.completedPickup: "confirmed_pickup",
    PackageStatus.delivering: "in_transit",
    PackageStatus.arrivedDelivery: "in_transit",
    PackageStatus.completedDelivery: "in_transit",
    PackageStatus.completedOrder: "completed",
    PackageStatus.handOverPending: "handover_pending",
    PackageStatus.removeOrdersPending: "remove_orders_pending",
  };

  String? get value => _mapValue[this];

  bool get isInPickup =>
      this == PackageStatus.pickup ||
      this == PackageStatus.arrivedShop ||
      this == PackageStatus.completedPickup ||
      this == PackageStatus.confirmedQuantity ||
      this == PackageStatus.removeOrdersPending;

  bool get isInDelivery =>
      this == PackageStatus.delivering ||
      this == PackageStatus.arrivedDelivery ||
      this == PackageStatus.completedDelivery ||
      this == PackageStatus.handOverPending;

  bool get isArrived =>
      this == PackageStatus.arrivedShop ||
      this == PackageStatus.arrivedDelivery ||
      this == PackageStatus.confirmedQuantity ||
      this == PackageStatus.removeOrdersPending;

  bool get hasPackage =>
      this != PackageStatus.pending && this != PackageStatus.assigned;
}

import 'package:oneship_mobile/features/delivery/data/models/response/get_packages_list_response.dart';

abstract class OrderScanningEvent {
  const OrderScanningEvent();
}

class OrderScanningGetListEvent extends OrderScanningEvent {
  final String pkgId;

  const OrderScanningGetListEvent(this.pkgId);
}

class OrderScanningValidateExistedEvent extends OrderScanningEvent {
  final String orderCode;

  const OrderScanningValidateExistedEvent(this.orderCode);
}

class OrderScanningConfirmFullQtyEvent extends OrderScanningEvent {
  const OrderScanningConfirmFullQtyEvent();
}

class OrderScanningDataChangeEvent extends OrderScanningEvent {
  final List<OrderPackage> orders;

  const OrderScanningDataChangeEvent(this.orders);
}

class OrderScanningErrorEvent extends OrderScanningEvent {
  final String message;

  const OrderScanningErrorEvent(this.message);
}

class OrderScanningSubmitRemovalOrdsEvent extends OrderScanningEvent {
  final List<String> odrIds;

  const OrderScanningSubmitRemovalOrdsEvent(this.odrIds);
}

class OrderScanningRemovalOdrsResponseEvent extends OrderScanningEvent {
  final bool isApproved;

  OrderScanningRemovalOdrsResponseEvent({required this.isApproved});
}

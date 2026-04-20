import 'package:oneship_mobile/core/routes/path_routes.dart';

enum ProfileHeaderItem { historyDelivery, payment, helpDesk, terms }

extension ProfileHeaderItemExt on ProfileHeaderItem {
  static const _mapLabel = {
    ProfileHeaderItem.historyDelivery: "history_delivery",
    ProfileHeaderItem.payment: "wallet_and_payment",
    ProfileHeaderItem.helpDesk: "help_desk",
    ProfileHeaderItem.terms: "terms_and_policies",
  };

  static const _mapIconPath = {
    ProfileHeaderItem.historyDelivery: "assets/icons/ic_history_delivery.svg",
    ProfileHeaderItem.payment: "assets/icons/ic_wallet.svg",
    ProfileHeaderItem.helpDesk: "assets/icons/ic_phone_call.svg",
    ProfileHeaderItem.terms: "assets/icons/ic_folder.svg",
  };

  static const _mapPathRoute = {
    ProfileHeaderItem.historyDelivery: PathRoutes.ordersHistoryPage,
    ProfileHeaderItem.payment: PathRoutes.walletAndPaymentPage,
    ProfileHeaderItem.helpDesk: "",
    ProfileHeaderItem.terms: "",
  };

  String get iconPath => _mapIconPath[this]!;

  String get label => _mapLabel[this]!;

  String get pathRoute => _mapPathRoute[this]!;
}

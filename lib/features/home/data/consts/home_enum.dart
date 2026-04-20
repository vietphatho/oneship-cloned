import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';

enum DrawerMenuItem { wallet, income, history, theme, exportLog }

extension DrawerMenuItemExt on DrawerMenuItem {
  static const _mapName = {
    DrawerMenuItem.wallet: "wallet_2",
    DrawerMenuItem.income: "income_2",
    DrawerMenuItem.history: "history",
    DrawerMenuItem.exportLog: "logs",
    DrawerMenuItem.theme: "theme",
  };

  static const _mapPathRoute = {
    DrawerMenuItem.wallet: PathRoutes.walletAndPaymentPage,
    DrawerMenuItem.income: PathRoutes.incomeStatisticReportPage,
    DrawerMenuItem.history: PathRoutes.ordersHistoryPage,
    DrawerMenuItem.exportLog: "export_log",
    DrawerMenuItem.theme: PathRoutes.themeOptionsPage,
  };

  static const _mapIcon = {
    DrawerMenuItem.wallet: "assets/icons/ic_wallet.svg",
    DrawerMenuItem.income: ImagePath.iconMoney2,
    DrawerMenuItem.history: ImagePath.iconClock,
    DrawerMenuItem.exportLog: ImagePath.iconBatch,
    DrawerMenuItem.theme: ImagePath.iconCamera,
  };

  String get name => _mapName[this]!;

  String get pathRoute => _mapPathRoute[this]!;

  String get iconPath => _mapIcon[this]!;
}

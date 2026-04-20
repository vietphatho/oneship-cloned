import 'package:oneship_mobile/core/base/base_import_components.dart';

class AppNavigator {
  static final GlobalKey<NavigatorState> globalKey =
      GlobalKey<NavigatorState>();

  static BuildContext get globalContext => globalKey.currentContext!;
}

import 'package:oneship_mobile/core/base/base_import_components.dart';

class AppLifecycleObserver with WidgetsBindingObserver {
  final void Function(AppLifecycleState state) onChanged;

  AppLifecycleObserver(this.onChanged);

  void start() {
    WidgetsBinding.instance.addObserver(this);
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    onChanged(state);
  }
}

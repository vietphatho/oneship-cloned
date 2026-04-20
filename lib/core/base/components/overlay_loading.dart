import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';

class OverlayLoading {
  static void show(BuildContext context) {
    Loading.createView(context);
  }

  static void hide(BuildContext context) {
    Loading.dismiss();
  }
}

class Loading {
  const Loading._();
  static final Loading _instance = const Loading._();
  factory Loading() => _instance;

  static OverlayState? overlayState;
  static OverlayEntry? _overlayEntry;

  static void createView(BuildContext context) {
    if (_overlayEntry != null) return; // tránh show nhiều lần
    overlayState = Overlay.of(context);
    Widget toastChild = const LoadingView();

    _overlayEntry = OverlayEntry(
      builder: (BuildContext context) => _showWidgetBasedOnPosition(toastChild),
    );
    overlayState!.insert(_overlayEntry!);
  }

  static Positioned _showWidgetBasedOnPosition(Widget child) {
    return Positioned(left: 0, right: 0, child: child);
  }

  static Future<void> dismiss() async {
    try {
      if (_overlayEntry != null) {
        if (_overlayEntry!.mounted) {
          _overlayEntry!.remove();
        }
        _overlayEntry = null;
        overlayState = null;
      }
    } catch (e, s) {
      debugPrint('⚠️ Overlay dismiss error: $e\n$s');
    }
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.getScreenWidth(),
      height: AppDimensions.getScreenHeight(),
      color: Colors.black54,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(ImagePath.logo, height: AppDimensions.mediumIconSize * 2),
          AppSpacing.vertical(AppDimensions.smallSpacing),
          const CircularProgressIndicator(color: AppColors.appColor),
        ],
      ),
    );
  }
}

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomTooltip {
  static OverlayEntry? _entry;

  static void show({
    required BuildContext context,
    required GlobalKey key,
    required Widget child,
    Duration duration = const Duration(milliseconds: 2500),
  }) {
    dismiss();

    final renderBox = key.currentContext!.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    final overlay = Overlay.of(context);

    final animationController = AnimationController(
      vsync: overlay,
      duration: const Duration(milliseconds: 200),
    );
    final fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeOut,
    );

    // approximate tooltip size (kept conservative) so we can clamp position inside viewport
    const double tooltipWidth = 160.0;
    const double tooltipHeightEstimate = 56.0;
    const double margin = 8.0;

    final media = MediaQuery.of(context);
    final screenW = media.size.width;
    final screenH = media.size.height;
    final statusBar = media.padding.top;

    // center tooltip horizontally over the target, then clamp to screen bounds
    double left = offset.dx + size.width / 2 - tooltipWidth / 2;
    left = left.clamp(margin, screenW - tooltipWidth - margin);

    // try place above target; if not enough space, place below
    double topAbove = offset.dy - tooltipHeightEstimate - 8.0;
    double topBelow = offset.dy + size.height + 8.0;
    double top;
    // if above is within visible area (consider status bar), use it; otherwise use below
    if (topAbove > statusBar + margin) {
      top = topAbove;
    } else if (topBelow + tooltipHeightEstimate < screenH - margin) {
      top = topBelow;
    } else {
      // fallback: clamp inside screen
      top = topAbove.clamp(
        margin + statusBar,
        screenH - tooltipHeightEstimate - margin,
      );
    }

    _entry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // background to catch taps (no fade)
            Positioned.fill(
              child: GestureDetector(
                onTap: dismiss,
                behavior: HitTestBehavior.translucent,
              ),
            ),
            // only the tooltip itself is animated/faded
            Positioned(
              left: left,
              top: top,
              width: tooltipWidth,
              child: Material(
                color: Colors.transparent,
                child: FadeTransition(
                  opacity: fadeAnimation,
                  child: _TooltipBubble(child: child),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(_entry!);
    animationController.forward(); // fade-in

    Future.delayed(duration, () async {
      await animationController.reverse(); // fade-out
      dismiss();
    });
  }

  static void dismiss() {
    _entry?.remove();
    _entry = null;
  }
}

class _TooltipBubble extends StatelessWidget {
  final Widget child;

  const _TooltipBubble({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral9,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.valueOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.valueOpacity(0.25),
            blurRadius: 20,
            spreadRadius: 8,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: child,
      ),
    );
  }
}

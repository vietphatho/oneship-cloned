import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/dot_loading.dart';
import 'package:oneship_mobile/core/base/components/liquid_glass_view.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/waiting_icon.dart';

class ProcessingAssignmentBar extends StatefulWidget {
  final bool visible;

  const ProcessingAssignmentBar({super.key, this.visible = false});

  @override
  State<ProcessingAssignmentBar> createState() =>
      _ProcessingAssignmentBarState();
}

class _ProcessingAssignmentBarState extends State<ProcessingAssignmentBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _animation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _offset = Offset.zero;
  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    if (!widget.visible) return const SizedBox.shrink();
    return GestureDetector(
      onPanUpdate: (details) {
        _controller.stop();
        final maxDragX = 50.0; // giới hạn trái/phải
        setState(() {
          final newDx = (_offset.dx + details.delta.dx).clamp(
            -maxDragX,
            maxDragX,
          );
          // Y không giới hạn
          final newDy = _offset.dy + details.delta.dy;
          _offset = Offset(newDx, newDy);
        });
      },
      onPanEnd: (_) {
        _animation = Tween<Offset>(
          begin: _offset,
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
        _controller
          ..reset()
          ..forward();
        _offset = Offset.zero;
      },

      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, child) {
          final value = _controller.isAnimating ? _animation.value : _offset;
          return Transform.translate(offset: value, child: child);
        },
        child: AnimatedOpacity(
          opacity: widget.visible ? 1.0 : 0.0,
          curve: Curves.easeInOut,
          duration: const Duration(milliseconds: 500),
          child: Padding(
            padding: AppDimensions.smallPaddingAll,
            child: LiquidGlassView(
              opacity: 0.3,
              borderRadius: AppDimensions.largeBorderRadius,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.xSmallSpacing,
                  vertical: AppDimensions.xxSmallSpacing,
                ),
                child: Row(
                  children: [
                    const WaitingIcon(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CustomText(
                              text: "waiting_for_confirm".tr(),
                              bold: true,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
                            const DotLoading(),
                          ],
                        ),
                        CustomText(
                          text: "system_is_processing_the_assignment".tr(),
                          color: colorScheme.onSurface,
                          size: TextSize.text,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

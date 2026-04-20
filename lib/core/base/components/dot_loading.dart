import 'dart:math';

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/size/text_size.dart';

class DotLoading extends StatefulWidget {
  const DotLoading({super.key});

  @override
  State<DotLoading> createState() => _DotLoadingState();
}

class _DotLoadingState extends State<DotLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dot(int index) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final value = (_controller.value + index * 0.2) % 1.0;
        final scale = 0.5 + sin(value * pi * 2) * 0.5;
        return Transform.scale(
          scale: scale.clamp(0.5, 1.0),
          child: CustomText(text: '•', size: TextSize.text),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, _dot),
    );
  }
}

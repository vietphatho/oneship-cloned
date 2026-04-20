import 'dart:math';

import 'package:oneship_mobile/core/base/base_import_components.dart';

class ConfettiOverlayEffect {
  static void show(BuildContext context) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _ConfettiOverlay(onFinish: () => entry.remove()),
    );

    overlay.insert(entry);
  }
}

class _ConfettiParticle {
  final double startX;
  final double size;
  final Duration delay;
  final Duration duration;
  final Color color;

  _ConfettiParticle({
    required this.startX,
    required this.size,
    required this.delay,
    required this.duration,
    required this.color,
  });
}

class _ConfettiOverlay extends StatefulWidget {
  const _ConfettiOverlay({required this.onFinish});

  final VoidCallback onFinish;

  @override
  State<_ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<_ConfettiOverlay>
    with TickerProviderStateMixin {
  late Size screenSize;
  final random = Random();
  late List<_ConfettiParticle> particles;
  late AnimationController _controller;

  final List<Color> redPalette = [
    Colors.red,
    Colors.redAccent,
    Colors.deepOrange,
    Colors.orangeAccent,
    const Color(0xFFB71C1C),
    const Color(0xFFD32F2F),
    const Color(0xFFFF5252),
    const Color(0xFFFF8A80),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // fade in
    _controller.forward();

    // sau 3s → fade out → remove
    Future.delayed(const Duration(seconds: 4), () async {
      await _controller.reverse();
      widget.onFinish();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    screenSize = MediaQuery.of(context).size;

    particles = List.generate(50, (index) {
      return _ConfettiParticle(
        startX: random.nextDouble() * screenSize.width,
        size: random.nextDouble() * 8 + 6,
        delay: Duration(milliseconds: random.nextInt(800)),
        duration: Duration(milliseconds: 2000 + random.nextInt(1000)),
        color: redPalette[random.nextInt(redPalette.length)],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(children: particles.map(_buildParticle).toList()),
    );
  }

  Widget _buildParticle(_ConfettiParticle p) {
    final controller = AnimationController(vsync: this, duration: p.duration);

    final animation = Tween<double>(
      begin: -20,
      end: screenSize.height + 40,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeIn));

    Future.delayed(p.delay, () {
      if (mounted) controller.forward();
    });

    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) {
        return Positioned(left: p.startX, top: animation.value, child: child!);
      },
      child: Container(
        width: p.size,
        height: p.size * 1.4,
        decoration: BoxDecoration(
          color: p.color,
          // borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

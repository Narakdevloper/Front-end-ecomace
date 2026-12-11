
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/widgets.dart';

class FloatingOrb extends StatefulWidget {
  const FloatingOrb({super.key, this.size = 220});

  final double size;

  @override
  State<FloatingOrb> createState() => _FloatingOrbState();
}

class _FloatingOrbState extends State<FloatingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dy = Tween(begin: 0.0, end: 14.0).transform(_controller.value);
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: const BoxDecoration(
          gradient: AuthTheme.orbGradient,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

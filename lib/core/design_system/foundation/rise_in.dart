import 'package:flutter/widgets.dart';

import '../tokens/token_context.dart';
import '../tokens/usayd_motion.dart';

/// Section rise on first paint: translateY 14 → 0 + fade over 700 ms,
/// staggered 70 ms per [index] (max 280 ms). Instant with reduced motion.
class RiseIn extends StatefulWidget {
  const RiseIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  late UsaydMotion _motion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = context.motion;
    if (_controller != null || !_motion.enabled) return;
    final delay = _motion.riseStagger * widget.index;
    final capped = delay > _motion.riseStaggerMax
        ? _motion.riseStaggerMax
        : delay;
    final total = _motion.rise + capped;
    final controller = AnimationController(vsync: this, duration: total);
    _controller = controller;
    controller.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || !_motion.enabled) return widget.child;
    final total = controller.duration!.inMilliseconds;
    final start = (total - _motion.rise.inMilliseconds) / total;
    final curve = CurvedAnimation(
      parent: controller,
      curve: Interval(start, 1, curve: UsaydMotion.ease),
    );
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
          offset: Offset(0, _motion.riseOffset * (1 - curve.value)),
          child: child,
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../tokens/token_context.dart';

/// Reveals [builder]'s content when it scrolls into view: it rises, fades and
/// settles in, [index] steps after the item before it. [builder] gets the
/// eased progress 0 → 1 so inner details (a bar filling) can follow along.
/// With reduced motion it is simply there (progress 1).
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    super.key,
    required this.builder,
    this.index = 0,
    this.stagger = const Duration(milliseconds: 90),
  });

  final Widget Function(BuildContext context, double progress) builder;
  final int index;
  final Duration stagger;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  ScrollPosition? _position;
  bool _started = false;
  bool _enabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _enabled = context.motion.enabled;
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_check);
      _position = position?..addListener(_check);
    }
    if (!_enabled) {
      _controller.value = 1;
      _started = true;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  void _check() {
    if (_started || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    if (top < screen * 0.92) {
      _started = true;
      Future<void>.delayed(widget.stagger * widget.index, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _curve,
    builder: (context, _) {
      final t = _curve.value;
      return Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 36 * (1 - t)),
          child: Transform.scale(
            scale: 0.94 + 0.06 * t,
            child: widget.builder(context, t),
          ),
        ),
      );
    },
  );
}

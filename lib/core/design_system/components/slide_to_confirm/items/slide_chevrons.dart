part of '../slide_to_confirm.dart';

/// Three chevrons pulsing in sequence (1.6 s, 0.18 s stagger). Static with
/// reduced motion.
class _SlideChevrons extends StatefulWidget {
  const _SlideChevrons({required this.color});

  final Color color;

  @override
  State<_SlideChevrons> createState() => _SlideChevronsState();
}

class _SlideChevronsState extends State<_SlideChevrons>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    if (motion.enabled) {
      _controller
        ..duration = motion.chevron
        ..repeat();
    } else {
      _controller
        ..stop()
        ..value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Opacity(
              opacity: _opacity(i),
              child: UsaydIcon(
                UsaydIcons.chevronRight,
                size: UsaydSize.iconS,
                color: widget.color,
                directional: true,
              ),
            ),
        ],
      ),
    ),
  );

  double _opacity(int i) {
    final t = (_controller.value - i * 0.1125) % 1;
    final wave = t < 0.5 ? t * 2 : (1 - t) * 2;
    return 0.25 + 0.75 * wave;
  }
}

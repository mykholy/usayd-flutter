part of '../toast_host.dart';

/// The thin line along the toast's bottom edge that shows the time left.
/// It shrinks toward the reading start and holds while the toast is
/// pressed. Hidden with reduced motion and for toasts that stay.
class _ToastCountdown extends StatefulWidget {
  const _ToastCountdown({required this.controller, required this.color});

  final ToastController controller;
  final Color color;

  @override
  State<_ToastCountdown> createState() => _ToastCountdownState();
}

class _ToastCountdownState extends State<_ToastCountdown>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    final life = widget.controller.lifetime;
    if (life != null) {
      _time
        ..duration = life
        ..forward();
    }
    widget.controller.addListener(_sync);
  }

  void _sync() {
    final c = widget.controller;
    if (c.paused || !c.visible) {
      _time.stop();
    } else if (c.lifetime != null && !_time.isAnimating) {
      _time.forward();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.controller.lifetime == null || !context.motion.enabled) {
      return const SizedBox.shrink();
    }
    return AnimatedBuilder(
      animation: _time,
      builder: (context, _) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: 1 - _time.value,
          child: SizedBox(
            height: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(UsaydRadius.full),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

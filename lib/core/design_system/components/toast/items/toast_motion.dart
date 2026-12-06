part of '../toast_host.dart';

/// Enter, leave, swipe and press for one toast.
///
/// It drops in on a spring (a little bouncier in Kids), leaves upward, or
/// follows the finger and leaves the way it was flung. Pressing it holds
/// the countdown. With reduced motion it appears and leaves without
/// movement.
class _ToastMotion extends StatefulWidget {
  const _ToastMotion({
    super.key,
    required this.message,
    required this.controller,
  });

  final ToastMessage message;
  final ToastController controller;

  @override
  State<_ToastMotion> createState() => _ToastMotionState();
}

class _ToastMotionState extends State<_ToastMotion>
    with TickerProviderStateMixin {
  late final AnimationController _show = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _settle = AnimationController(vsync: this);
  Offset _drag = Offset.zero;
  Animation<Offset>? _dragBack;
  bool _flung = false;
  bool _started = false;

  ToastController get _toasts => widget.controller;

  @override
  void initState() {
    super.initState();
    _toasts.addListener(_onToasts);
    _settle.addListener(() {
      final back = _dragBack;
      if (back != null) setState(() => _drag = back.value);
    });
    _haptic(widget.message.tone);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final motion = context.motion;
    if (!motion.enabled) {
      _show.value = 1;
      return;
    }
    final spring = motion.gentle
        ? const SpringDescription(mass: 1, stiffness: 320, damping: 19)
        : const SpringDescription(mass: 1, stiffness: 420, damping: 27);
    _show.animateWith(SpringSimulation(spring, 0, 1, 0));
  }

  @override
  void dispose() {
    _toasts.removeListener(_onToasts);
    _show.dispose();
    _settle.dispose();
    super.dispose();
  }

  static void _haptic(ToastTone tone) => switch (tone) {
    ToastTone.success => HapticFeedback.lightImpact(),
    ToastTone.info => HapticFeedback.selectionClick(),
    ToastTone.warning => HapticFeedback.mediumImpact(),
    ToastTone.error => HapticFeedback.heavyImpact(),
  };

  void _onToasts() {
    if (_toasts.visible || _toasts.current != widget.message) return;
    final motion = context.motion;
    if (_flung || !motion.enabled) {
      _done();
      return;
    }
    _show
        .animateTo(0, duration: motion.slow, curve: Curves.easeInCubic)
        .whenCompleteOrCancel(_done);
  }

  void _done() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_toasts.current == widget.message) _toasts.exited();
  });

  void _onDragUpdate(DragUpdateDetails d) {
    if (!_toasts.visible) return;
    final dy = d.delta.dy > 0 && _drag.dy >= 0 ? d.delta.dy * 0.2 : d.delta.dy;
    setState(() => _drag += Offset(d.delta.dx, dy));
  }

  void _onDragEnd(DragEndDetails d, double width) {
    if (!_toasts.visible) return;
    final v = d.velocity.pixelsPerSecond;
    final up = _drag.dy < -28 || v.dy < -450;
    final side = _drag.dx.abs() > width * 0.3 || v.dx.abs() > 700;
    if (up || side) {
      final target = up
          ? Offset(_drag.dx, -160)
          : Offset((_drag.dx + v.dx * 0.1).sign * width * 1.2, _drag.dy);
      _flung = true;
      _animateDrag(target, then: _toasts.dismiss);
    } else {
      _animateDrag(Offset.zero);
    }
  }

  void _animateDrag(Offset target, {VoidCallback? then}) {
    final motion = context.motion;
    _dragBack = Tween(begin: _drag, end: target).animate(
      CurvedAnimation(parent: _settle, curve: UsaydMotion.standardCurve),
    );
    _settle.duration = motion.slow;
    _settle.forward(from: 0).whenCompleteOrCancel(() => then?.call());
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Listener(
      onPointerDown: (_) => _toasts.pause(),
      onPointerUp: (_) => _toasts.resume(),
      onPointerCancel: (_) => _toasts.resume(),
      child: GestureDetector(
        onPanUpdate: _onDragUpdate,
        onPanEnd: (d) => _onDragEnd(d, box.maxWidth),
        child: AnimatedBuilder(
          animation: _show,
          builder: (context, child) {
            final v = _show.value;
            final settled = v.clamp(0.0, 1.0);
            final fade = (_drag.distance / 180).clamp(0.0, 0.6);
            return Opacity(
              opacity: ((settled * 1.6).clamp(0.0, 1.0) - fade).clamp(0, 1),
              child: Transform.translate(
                offset: Offset(0, (1 - v) * -72) + _drag,
                child: Transform.scale(scale: 0.94 + 0.06 * v, child: child),
              ),
            );
          },
          child: _ToastCard(message: widget.message, controller: _toasts),
        ),
      ),
    ),
  );
}

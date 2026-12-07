part of '../chat_thread_screen.dart';

/// A message that arrives while the thread is open rises into place from
/// its sender's side: a short lift, a fade and a slight scale. Messages
/// already there, older pages and reduced motion stay still. The structure
/// is the same either way, so a bubble keeps its state when it settles.
class _Arrival extends StatelessWidget {
  const _Arrival({
    super.key,
    required this.animate,
    required this.mine,
    required this.child,
    this.onEnd,
  });

  final bool animate;
  final bool mine;
  final Widget child;
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final from = animate && motion.enabled ? 0.0 : 1.0;
    final anchor =
        (mine
                ? AlignmentDirectional.bottomEnd
                : AlignmentDirectional.bottomStart)
            .resolve(Directionality.of(context));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from, end: 1),
      duration: motion.slow,
      curve: UsaydMotion.standardCurve,
      onEnd: onEnd,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 14),
          child: Transform.scale(
            scale: 0.92 + 0.08 * t,
            alignment: anchor,
            child: child,
          ),
        ),
      ),
    );
  }
}

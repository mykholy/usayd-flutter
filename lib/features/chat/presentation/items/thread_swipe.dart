part of '../chat_thread_screen.dart';

/// Swipe to reply (USYD-767): dragging a bubble toward the reading end
/// uncovers a reply mark behind it. Past [_reach] the mark lights up with a
/// tick of haptics, and letting go starts the reply; the bubble springs back
/// either way (at once under reduced motion). Screen readers use the Reply
/// action instead.
class _SwipeToReply extends StatefulWidget {
  const _SwipeToReply({required this.onReply, required this.child});

  /// Null when the message cannot be replied to: the bubble does not move.
  final VoidCallback? onReply;
  final Widget child;

  @override
  State<_SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<_SwipeToReply> {
  /// The drag that commits the reply, and the furthest the bubble goes.
  static const _reach = 64.0;
  static const _max = 88.0;

  double _dx = 0;
  bool _dragging = false;

  double get _sign => context.isRtl ? -1 : 1;

  void _update(DragUpdateDetails d) {
    final was = _dx >= _reach;
    setState(() {
      _dragging = true;
      _dx = (_dx + d.delta.dx * _sign).clamp(0.0, _max);
    });
    if (_dx >= _reach && !was) unawaited(HapticFeedback.selectionClick());
  }

  void _end([Object? _]) {
    if (_dx >= _reach) widget.onReply?.call();
    setState(() {
      _dragging = false;
      _dx = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onReply == null) return widget.child;
    final c = context.tokens;
    final motion = context.motion;
    return GestureDetector(
      excludeFromSemantics: true,
      onHorizontalDragUpdate: _update,
      onHorizontalDragEnd: _end,
      onHorizontalDragCancel: _end,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _dx),
        duration: _dragging ? Duration.zero : motion.base,
        curve: UsaydMotion.standardCurve,
        child: widget.child,
        builder: (context, dx, child) {
          final progress = (dx / _reach).clamp(0.0, 1.0);
          final armed = dx >= _reach;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Built only while the bubble is away from its place.
              if (dx > 0)
                PositionedDirectional(
                  start: UsaydSpace.s8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Opacity(
                      opacity: progress,
                      child: Transform.scale(
                        scale: 0.6 + 0.4 * progress,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: armed ? c.lamp : c.bgSunken,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(UsaydSpace.s6),
                            child: UsaydIcon(
                              UsaydIcons.reply,
                              size: UsaydSize.iconS,
                              color: armed ? c.onLamp : c.tx2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Transform.translate(offset: Offset(dx * _sign, 0), child: child),
            ],
          );
        },
      ),
    );
  }
}

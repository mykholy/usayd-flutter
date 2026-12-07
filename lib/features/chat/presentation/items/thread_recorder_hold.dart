part of '../chat_thread_screen.dart';

/// How far the finger slides while holding the mic (USYD-768), in logical
/// pixels: toward the start edge to throw the recording away, up to lock
/// it.
abstract final class _Hold {
  static const cancelAt = 110.0;
  static const lockAt = 80.0;
}

/// Hold to record (USYD-768) around the round button: a long press on the
/// mic records while the finger stays down. Sliding toward the start edge
/// throws the recording away, sliding up locks it, and letting go sends
/// it. Screen readers use the tap instead, so the gesture is hidden from
/// them. While held, the lock hint floats above the button.
class _HoldToRecord extends StatelessWidget {
  const _HoldToRecord({
    required this.enabled,
    required this.held,
    required this.slide,
    required this.onStart,
    required this.onMove,
    required this.onEnd,
    required this.child,
  });

  /// The mic shows: a long press may start recording.
  final bool enabled;
  final bool held;
  final ValueListenable<Offset> slide;
  final VoidCallback onStart;
  final ValueChanged<Offset> onMove;
  final VoidCallback onEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The callbacks stay set while a hold goes on, so the gesture is kept
    // when the button changes under the finger.
    return GestureDetector(
      excludeFromSemantics: true,
      onLongPressStart: (_) => enabled ? onStart() : null,
      onLongPressMoveUpdate: (d) => onMove(d.localOffsetFromOrigin),
      onLongPressEnd: (_) => onEnd(),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          child,
          if (held) Positioned(bottom: 60, child: _LockHint(slide: slide)),
        ],
      ),
    );
  }
}

/// Above the held mic: a lock with an up chevron, rising with the finger.
class _LockHint extends StatelessWidget {
  const _LockHint({required this.slide});

  final ValueListenable<Offset> slide;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return ValueListenableBuilder<Offset>(
      valueListenable: slide,
      builder: (context, s, child) =>
          Transform.translate(offset: Offset(0, -s.dy / 2), child: child),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.bgRaised,
            borderRadius: BorderRadius.circular(UsaydRadius.xl),
            border: Border.all(color: c.line),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: UsaydSpace.s8,
              vertical: UsaydSpace.s10,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: UsaydSpace.s4,
              children: [
                UsaydIcon(UsaydIcons.lock, size: UsaydSize.iconM, color: c.tx2),
                UsaydIcon(
                  UsaydIcons.chevronUp,
                  size: UsaydSize.iconS,
                  color: c.tx3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// While held, in place of the levels: “‹ Slide to cancel”, following the
/// finger toward the start edge and fading as it nears the end.
class _SlideHint extends StatelessWidget {
  const _SlideHint({required this.slide});

  final ValueListenable<Offset> slide;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final toStart = context.isRtl ? 1.0 : -1.0;
    return ExcludeSemantics(
      child: ValueListenableBuilder<Offset>(
        valueListenable: slide,
        builder: (context, s, child) => Opacity(
          opacity: 1 - 0.8 * (s.dx / _Hold.cancelAt).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(toStart * s.dx * 0.6, 0),
            child: child,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: UsaydSpace.s4,
          children: [
            UsaydIcon(
              UsaydIcons.chevronLeft,
              directional: true,
              size: UsaydSize.iconS,
              color: c.tx3,
            ),
            Flexible(
              child: Text(
                context.l10n.chatRecordSlide,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.caption.copyWith(color: c.tx2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

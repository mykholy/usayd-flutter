part of '../chat_thread_screen.dart';

/// What a bubble can ask of the thread's player.
typedef _AudioControls = ({
  ValueListenable<PlaybackState> state,
  ValueChanged<ChatMessage> toggle,
  VoidCallback speed,
  void Function(ChatMessage message, double fraction) seek,
});

/// A voice note or a recitation inside its bubble (USYD-768): play or
/// pause, the waveform filling as it plays (a tap jumps there), the time
/// and the speed. A recitation also names its passage and, once graded,
/// shows the teacher's grade with the tajweed points; mine waits for it.
class _AudioCard extends StatelessWidget {
  const _AudioCard({
    required this.message,
    required this.state,
    required this.controls,
  });

  final ChatMessage message;
  final PlaybackState state;
  final _AudioControls controls;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final l10n = context.l10n;
    final m = message;
    final mine = m.mine;
    final body = m.body is AudioBody ? m.body! as AudioBody : null;
    final length = m.duration ?? Duration.zero;
    final active = state.messageId == m.id;
    final recitation = m.kind == MessageKind.recitation;
    final fg = mine ? c.txOnBrand : c.tx;
    final quiet = mine ? c.txOnBrand2 : c.tx3;
    final accent = mine ? c.lamp : c.txBrand;
    final grade = body?.grade;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s8,
        children: [
          if (recitation)
            Row(
              spacing: UsaydSpace.s6,
              children: [
                UsaydIcon(
                  UsaydIcons.audioLines,
                  size: UsaydSize.iconS,
                  color: accent,
                ),
                Flexible(
                  child: Text(
                    chatSpoken(context, [l10n.chatKind('recitation'), m.text]),
                    style: t.labelS.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          Row(
            spacing: UsaydSpace.s10,
            children: [
              _PlayButton(
                playing: active && state.playing,
                mine: mine,
                onTap: () => controls.toggle(m),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: UsaydSpace.s2,
                  children: [
                    ChatWaveform(
                      bars: body?.waveform ?? const [],
                      progress: active ? state.progress(length) : 0,
                      played: accent,
                      rest: quiet.withValues(alpha: 0.45),
                      onSeek: (f) => controls.seek(m, f),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chatClock(
                              context,
                              active ? state.position : length,
                            )!,
                            style: t.caption.copyWith(
                              color: quiet,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        _SpeedChip(
                          speed: state.speed,
                          mine: mine,
                          onTap: controls.speed,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (grade != null)
            _GradeBlock(grade: grade, mine: mine)
          else if (recitation && mine)
            Row(
              spacing: UsaydSpace.s6,
              children: [
                UsaydIcon(
                  UsaydIcons.hourglass,
                  size: UsaydSize.iconS,
                  color: quiet,
                ),
                Flexible(
                  child: Text(
                    l10n.chatAwaitingGrade,
                    style: t.caption.copyWith(color: quiet),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Round play/pause: lamp gold on my night bubble, the brand on theirs.
class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.playing,
    required this.mine,
    required this.onTap,
  });

  final bool playing;
  final bool mine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      child: SizedBox.square(
        dimension: UsaydSize.touchMin,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: mine ? c.lamp : c.bgBrand,
            ),
            child: SizedBox.square(
              dimension: 40,
              child: AnimatedSwitcher(
                duration: context.motion.fast,
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: UsaydIcon(
                  playing ? UsaydIcons.pause : UsaydIcons.play,
                  key: ValueKey(playing),
                  size: UsaydSize.iconM,
                  color: mine ? c.onLamp : c.txOnBrand,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// “1.5×”: a tap moves to the next speed.
class _SpeedChip extends StatelessWidget {
  const _SpeedChip({
    required this.speed,
    required this.mine,
    required this.onTap,
  });

  final double speed;
  final bool mine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(UsaydSpace.s4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: mine ? c.txOnBrand.withValues(alpha: 0.14) : c.bgSunken,
            borderRadius: BorderRadius.circular(UsaydRadius.full),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: UsaydSpace.s8,
              vertical: UsaydSpace.s2,
            ),
            child: Text(
              chatSpeedLabel(context, speed),
              style: context.type.labelS.copyWith(
                color: mine ? c.txOnBrand : c.tx2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

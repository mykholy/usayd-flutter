part of '../inbox_screen.dart';

/// Initials on a soft tone picked from the person's id (stable per person),
/// with an online dot. Initials only — no photos without written rights.
class _ConversationAvatar extends StatelessWidget {
  const _ConversationAvatar({required this.person, required this.presence});

  static const double size = 52;

  final ChatPerson person;
  final Presence presence;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final tones = [
      (c.bgBrandSoft, c.txBrand),
      (c.bgAccentSoft, c.txAccent),
      (c.lockBg, c.lock),
      (c.clayBg, c.clay),
      (c.aiBg, c.ai),
      (c.infoBg, c.info),
    ];
    final (bg, fg) =
        tones[person.id.codeUnits.fold(0, (a, b) => a + b) % tones.length];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [bg, Color.lerp(bg, fg, 0.16)!],
                  ),
                  border: Border.all(color: fg.withValues(alpha: 0.18)),
                ),
                child: Center(
                  child: Text(
                    _initials(person.name),
                    maxLines: 1,
                    style: context.type.title.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
            if (presence.online)
              PositionedDirectional(
                end: 1,
                bottom: 1,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: c.ok,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.bgRaised, width: 2.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One Arabic letter (joined letters would read as a word), or two Latin
/// initials.
String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  final first = words.first.characters.first;
  if (!RegExp('[A-Za-z]').hasMatch(first) || words.length < 2) return first;
  return '$first${words[1].characters.first}'.toUpperCase();
}

/// Unread count pill: lamp, or quiet grey when the conversation is muted.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count, required this.muted});

  final int count;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final text = count > 99 ? '99+' : count.toString();
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: muted ? c.bgSubtle : c.lamp,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
      ),
      child: Text(
        context.fmt.digits(text),
        style: context.type.labelS.copyWith(
          color: muted ? c.tx2 : c.onLamp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Three dots rising in turn; still dots with reduced motion.
class _TypingDots extends StatefulWidget {
  const _TypingDots({required this.color});

  final Color color;

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.enabled) {
      if (!_controller.isAnimating) unawaited(_controller.repeat());
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        for (var i = 0; i < 3; i++)
          Transform.translate(
            offset: Offset(0, -2.5 * _wave(_controller.value, i)),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: widget.color.withValues(
                  alpha: 0.45 + 0.55 * _wave(_controller.value, i),
                ),
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    ),
  );

  /// 0 → 1 → 0 for dot [i], a third of the cycle after the previous one.
  static double _wave(double v, int i) {
    final p = (v - i / 3) % 1;
    return p < 0.4 ? Curves.easeInOut.transform(1 - (p - 0.2).abs() / 0.2) : 0;
  }
}

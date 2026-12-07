part of '../chat_thread_screen.dart';

/// What the recording bar shows: how long it runs, and the latest levels
/// (0–1), oldest first.
typedef _Take = ({Duration elapsed, List<double> levels});

/// In place of the field while recording (USYD-768): Delete, a red dot
/// that breathes (still with reduced motion), the time, and the live
/// levels, the newest at the end edge. While the mic is [held], “Slide to
/// cancel” stands in for Delete and the levels. Screen readers hear
/// “Recording a voice message” with the time.
class _RecorderBar extends StatelessWidget {
  const _RecorderBar({
    required this.take,
    required this.onDelete,
    required this.held,
    required this.slide,
  });

  final ValueListenable<_Take> take;
  final VoidCallback onDelete;
  final bool held;
  final ValueListenable<Offset> slide;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: BorderRadius.circular(UsaydRadius.xl),
        border: Border.all(color: c.line),
      ),
      child: ConstrainedBox(
        // As tall as the field with one line.
        constraints: const BoxConstraints(minHeight: 46),
        child: Row(
          children: [
            if (held)
              const SizedBox(width: UsaydSpace.s16)
            else
              _FieldKey(
                icon: UsaydIcons.trash2,
                label: l10n.chatRecordDelete,
                onTap: onDelete,
              ),
            const _RecordDot(),
            const SizedBox(width: UsaydSpace.s8),
            ValueListenableBuilder<_Take>(
              valueListenable: take,
              builder: (context, t, _) {
                final time = chatClock(context, t.elapsed)!;
                return Semantics(
                  label: l10n.chatRecording,
                  value: time,
                  excludeSemantics: true,
                  child: Text(
                    time,
                    style: context.type.body.copyWith(
                      color: c.tx,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: UsaydSpace.s12),
            Expanded(
              child: held
                  ? _SlideHint(slide: slide)
                  : ExcludeSemantics(
                      child: CustomPaint(
                        size: const Size.fromHeight(28),
                        painter: _LevelsPainter(
                          take: take,
                          color: c.txBrand,
                          rtl: context.isRtl,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: UsaydSpace.s16),
          ],
        ),
      ),
    );
  }
}

/// The red recording dot. It breathes while motion is on.
class _RecordDot extends StatefulWidget {
  const _RecordDot();

  @override
  State<_RecordDot> createState() => _RecordDotState();
}

class _RecordDotState extends State<_RecordDot>
    with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    if (motion.enabled) {
      _breath
        ..duration = motion.lampDot
        ..repeat(reverse: true);
    } else {
      _breath
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(_breath),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.tokens.err,
        ),
        child: const SizedBox.square(dimension: 10),
      ),
    );
  }
}

/// The live levels as round bars from the middle line, the newest at the
/// end edge (the left in Arabic), older ones moving toward the start.
class _LevelsPainter extends CustomPainter {
  _LevelsPainter({required this.take, required this.color, required this.rtl})
    : super(repaint: take);

  static const _bar = 3.0;
  static const _gap = 2.0;
  static const _flat = 0.1;

  final ValueListenable<_Take> take;
  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final levels = take.value.levels;
    final fit = ((size.width + _gap) / (_bar + _gap)).floor();
    final from = levels.length > fit ? levels.length - fit : 0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = _bar
      ..strokeCap = StrokeCap.round;
    final mid = size.height / 2;
    final reach = (size.height - _bar) / 2;
    for (var i = from; i < levels.length; i++) {
      final back = (levels.length - 1 - i) * (_bar + _gap) + _bar / 2;
      final x = rtl ? back : size.width - back;
      final h = levels[i].clamp(_flat, 1.0) * reach;
      canvas.drawLine(Offset(x, mid - h), Offset(x, mid + h), paint);
    }
  }

  @override
  bool shouldRepaint(_LevelsPainter old) =>
      old.take != take || old.color != color || old.rtl != rtl;
}

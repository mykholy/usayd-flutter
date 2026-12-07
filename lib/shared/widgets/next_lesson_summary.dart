import 'package:material_ui/material_ui.dart';

import '../../core/contracts/shared_views.dart';
import '../../core/design_system/design_system.dart';
import 'context_format.dart';

/// Night-hero glass card for the next lesson (Today and Lessons):
/// “Next lesson · today” → programme · teacher → 7:00 PM (UTC+03:00).
///
/// Read as one summary by screen readers. [now] decides “today” vs a date.
class NextLessonSummary extends StatelessWidget {
  const NextLessonSummary({
    super.key,
    required this.lesson,
    required this.now,
    this.showOffset = true,
  });

  final LessonEntry lesson;
  final DateTime now;

  /// Off where a zone chip next to the card already states the offset.
  final bool showOffset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final b = lesson.booking;
    final zone = b.timezone ?? 'UTC';
    final time = showOffset
        ? l10n.commonTimeWithOffset(
            fmt.time(b.startAt, zone),
            fmt.offsetLabel(b.startAt, zone),
          )
        : fmt.time(b.startAt, zone);
    final day = fmt.isSameLocalDay(b.startAt, now, zone)
        ? l10n.commonToday
        : fmt.shortDate(b.startAt, zone);
    final program = lesson.program;
    final teacher = lesson.teacherName;
    return MergeSemantics(
      child: GlassSummaryCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: UsaydSpace.s12,
          children: [
            const _LessonGlyph(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: UsaydSpace.s4,
                children: [
                  Text(
                    l10n.todayNextLesson(day),
                    style: context.type.caption.copyWith(
                      color: context.surfaceTx2,
                    ),
                  ),
                  if (program != null)
                    ContentSlot.data(
                      slotKey: 'today.next_lesson.teacher',
                      child: Text(
                        teacher == null
                            ? context.loc(program)
                            : l10n.todayLessonMeta(
                                context.loc(program),
                                teacher,
                              ),
                        style: context.type.title.copyWith(
                          color: context.surfaceTx,
                        ),
                      ),
                    ),
                  Row(
                    spacing: UsaydSpace.s6,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          UsaydIcons.clock,
                          size: UsaydSize.iconS,
                          color: context.surfaceTx2,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          time,
                          style: context.type.label.copyWith(
                            color: context.surfaceTx,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Live-lesson mark: a lamp-tinted tile so the card reads as “a class”
/// at a glance. Decorative — the text carries the meaning.
class _LessonGlyph extends StatelessWidget {
  const _LessonGlyph();

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    // Night: lamp-tinted glass. Paper: a solid yellow tile with an ink glyph.
    final night = context.onNight;
    return ExcludeSemantics(
      child: Container(
        width: UsaydSize.iconBox,
        height: UsaydSize.iconBox,
        decoration: BoxDecoration(
          color: night ? c.lamp.withValues(alpha: 0.16) : c.lamp,
          borderRadius: BorderRadius.circular(UsaydRadius.ico),
          border: night
              ? Border.all(color: c.lamp.withValues(alpha: 0.32))
              : null,
        ),
        child: Icon(
          UsaydIcons.video,
          size: UsaydSize.iconM,
          color: night ? c.lamp : c.onLamp,
        ),
      ),
    );
  }
}

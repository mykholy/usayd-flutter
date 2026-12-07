part of '../schedule_builder_screen.dart';

/// Every date of the first cycle in the learner's time and the teacher's,
/// with busy dates marked and a way to swap just that date.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.viewModel,
    required this.setup,
    required this.view,
  });

  final ScheduleBuilderViewModel viewModel;
  final ScheduleSetup setup;
  final ScheduleView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (view.lessons.isEmpty) return const SizedBox.shrink();
    final teacherZone = setup.availability.teacherZoneId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s10,
      children: [
        Text(
          l10n.schedulePreviewTitle(context.fmt.count(view.lessons.length)),
          style: context.type.h3,
        ),
        if (view.check.noRoom)
          InlineAlert(
            key: const ValueKey('schedule-no-room'),
            title: l10n.scheduleNoRoomTitle,
            body: l10n.scheduleNoRoomBody,
            tone: AlertTone.warn,
            action: UsaydButton(
              label: l10n.scheduleOtherTeacher,
              variant: UsaydButtonVariant.secondary,
              size: UsaydButtonSize.sm,
              onPressed: () => context.push(AppRoute.teachers),
            ),
          ),
        for (final l in view.lessons)
          _LessonRow(
            key: ValueKey('schedule-lesson-${l.index}'),
            lesson: l,
            learnerZone: view.learnerZoneId,
            teacherZone: teacherZone,
            conflict: view.check.conflictAt(l.index),
            onSwap: (to) => viewModel.swap(l.index, to),
          ),
      ],
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    super.key,
    required this.lesson,
    required this.learnerZone,
    required this.teacherZone,
    required this.conflict,
    required this.onSwap,
  });

  final PlannedLesson lesson;
  final String learnerZone;
  final String teacherZone;
  final LessonConflict? conflict;
  final ValueChanged<DateTime> onSwap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final busy = conflict;
    final note = switch (lesson.note) {
      ZoneNote.gap => l10n.scheduleGapNote,
      ZoneNote.overlap => l10n.scheduleOverlapNote,
      ZoneNote.none => null,
    };
    return Container(
      padding: const EdgeInsets.all(UsaydSpace.s12),
      decoration: BoxDecoration(
        color: busy == null ? c.bgRaised : c.warnBg,
        borderRadius: BorderRadius.circular(UsaydRadius.md),
        border: Border.all(color: busy == null ? c.line : c.warn),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s6,
        children: [
          Text(
            '${fmt.shortDate(lesson.startUtc, learnerZone)} · '
            '${fmt.time(lesson.startUtc, learnerZone)}',
            style: context.type.label,
          ),
          if (lesson.swapped || busy != null)
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s6,
              children: [
                if (lesson.swapped)
                  StatusChip(label: l10n.scheduleSwapped, tone: ChipTone.ok),
                if (busy != null)
                  StatusChip(label: l10n.scheduleBusy, tone: ChipTone.warn),
              ],
            ),
          Text(
            l10n.scheduleTeacherTime(fmt.time(lesson.startUtc, teacherZone)),
            style: context.type.caption.copyWith(color: c.tx2),
          ),
          if (note != null)
            Text(note, style: context.type.caption.copyWith(color: c.tx2)),
          if (busy != null && busy.alternatives.isNotEmpty)
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.scheduleSwapTo, style: context.type.caption),
                for (final alt in busy.alternatives)
                  _DayChip(
                    key: ValueKey(
                      'schedule-alt-${lesson.index}-'
                      '${alt.millisecondsSinceEpoch}',
                    ),
                    label:
                        '${fmt.shortDate(alt, learnerZone)} '
                        '${fmt.time(alt, learnerZone)}',
                    selected: false,
                    onTap: () => onSwap(alt),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

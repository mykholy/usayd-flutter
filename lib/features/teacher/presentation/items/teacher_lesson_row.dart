part of '../teacher_today_screen.dart';

/// “5:00 PM · Learner A (minor)” / “Tajweed · LiveKit” + Start on the next.
class _TeacherLessonRow extends StatelessWidget {
  const _TeacherLessonRow({
    required this.lesson,
    required this.zoneId,
    required this.isNext,
    required this.last,
  });

  final TeacherLesson lesson;
  final String zoneId;
  final bool isNext;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sep = l10n.commonSeparator;
    final entry = lesson.entry;
    final name = lesson.minor
        ? '${lesson.learnerLabel} ${l10n.teacherMinor}'
        : lesson.learnerLabel;
    final program = entry.program;
    final provider = entry.providerName;
    final subtitle = [
      if (program != null) context.loc(program),
      ?provider,
    ].join(sep);
    return ListRow(
      leadingIcon: UsaydIcons.user,
      title: l10n.teacherRowTitle(
        context.fmt.time(entry.booking.startAt, zoneId),
        name,
      ),
      subtitle: subtitle.isEmpty ? null : subtitle,
      showDivider: !last,
      trailing: isNext
          ? UsaydButton(
              label: l10n.teacherStart,
              size: UsaydButtonSize.sm,
              variant: UsaydButtonVariant.accent,
              onPressed: () => context.push(
                sl<FeatureFlags>().teacherClassroomV1
                    ? AppRoute.teacherLive(
                        entry.booking.lessonId ?? entry.booking.id,
                      )
                    : AppRoute.web(WebDestination.teacherClassroom),
              ),
            )
          : null,
    );
  }
}

part of '../teacher_today_screen.dart';

/// “Today’s learners · 3 lessons · first in 25 min” + initials stack.
class _LearnersSummaryCard extends StatelessWidget {
  const _LearnersSummaryCard({
    required this.view,
    required this.minutesToFirst,
  });

  final TeacherDayView view;
  final int? minutesToFirst;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final count = view.lessons.length;
    final minutes = minutesToFirst;
    final summary = [
      l10n.teacherLessonCount(count, fmt.count(count)),
      if (minutes != null) l10n.teacherFirstIn(minutes, fmt.count(minutes)),
    ].join(l10n.commonSeparator);
    return UsaydCard(
      variant: UsaydCardVariant.featured,
      child: Row(
        spacing: UsaydSpace.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.teacherLearnersTitle, style: context.type.title),
                Text(
                  summary,
                  style: context.type.caption.copyWith(
                    color: context.tokens.tx2,
                  ),
                ),
              ],
            ),
          ),
          AvatarStack(
            initials: [for (final l in view.lessons) l.initial],
            semanticLabel: l10n.teacherParticipants,
          ),
        ],
      ),
    );
  }
}

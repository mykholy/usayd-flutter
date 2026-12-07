part of '../chat_thread_screen.dart';

/// Homework from the teacher (USYD-768): the task, when it is due (late in
/// the error tone, done in the success tone) and, for the learner, a button
/// that marks it done; tapped again, it takes that back. The teacher sees
/// the learner's progress.
class _HomeworkCard extends StatelessWidget {
  const _HomeworkCard({
    required this.message,
    required this.homework,
    required this.zone,
    required this.actions,
  });

  final ChatMessage message;
  final HomeworkBody homework;
  final String zone;
  final _CardActions actions;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final m = message;
    final mine = m.mine;
    final now = actions.now();
    final label = _homeworkStatusLabel(context, m, homework, now, zone);
    final (tone, icon) = switch (MessageRules.homeworkStatus(homework, now)) {
      HomeworkStatus.done => (ChipTone.ok, UsaydIcons.circleCheck),
      HomeworkStatus.overdue => (ChipTone.err, UsaydIcons.circleAlert),
      HomeworkStatus.open => (ChipTone.neutral, UsaydIcons.calendarClock),
    };
    final done = homework.done;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          _CardHeader(
            icon: UsaydIcons.clipboardCheck,
            label: l10n.chatKind('homework'),
            mine: mine,
            status: label == null
                ? null
                : StatusChip(
                    label: label,
                    tone: tone,
                    icon: icon,
                    onNight: mine,
                  ),
          ),
          if (m.text.isNotEmpty)
            Text(
              m.text,
              textDirection: ThreadRules.isRtl(m.text) ?? context.isRtl
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              style: context.type.body.copyWith(
                color: mine ? c.txOnBrand : c.tx,
                decoration: done ? TextDecoration.lineThrough : null,
                decorationColor: mine ? c.txOnBrand2 : c.tx3,
              ),
            ),
          if (MessageRules.canMarkHomework(m))
            _CardButton(
              icon: done ? UsaydIcons.circleCheck : UsaydIcons.circle,
              label: done ? l10n.chatHomeworkDone : l10n.chatMarkDone,
              mine: mine,
              on: done,
              onTap: () => actions.homework(m),
            ),
        ],
      ),
    );
  }
}

/// “Done”, “Overdue”, “Due today”, “Due tomorrow”, the weekday within a
/// week, else the date. Without a due time: “Not done yet” for the teacher
/// who set it, nothing for the learner (the button says it).
String? _homeworkStatusLabel(
  BuildContext context,
  ChatMessage m,
  HomeworkBody homework,
  DateTime now,
  String zone,
) {
  final l10n = context.l10n;
  final fmt = context.fmt;
  final due = homework.due;
  if (due == null) {
    return homework.done
        ? l10n.chatHomeworkDone
        : m.mine
        ? l10n.chatHomeworkOpen
        : null;
  }
  final parts = fmt.dateParts(due, zone);
  return switch (MessageRules.homeworkStatus(homework, now)) {
    HomeworkStatus.done => l10n.chatHomeworkDone,
    HomeworkStatus.overdue => l10n.chatOverdue,
    _ when fmt.isSameLocalDay(due, now, zone) => l10n.chatDueToday,
    _ when fmt.isSameLocalDay(due, now.add(const Duration(days: 1)), zone) =>
      l10n.chatDueTomorrow,
    _ => l10n.chatDueOn(
      due.difference(now) < const Duration(days: 6)
          ? parts.weekday
          : '${parts.day} ${parts.month}',
    ),
  };
}

part of '../today_screen.dart';

/// Next-lesson summary, then slide to join (enabled only inside the join
/// window; otherwise disabled with the reason shown under it).
class _NextLessonGlassCard extends StatelessWidget {
  const _NextLessonGlassCard({required this.lesson, required this.viewModel});

  final LessonEntry lesson;
  final TodayViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final b = lesson.booking;
    final lessonId = b.lessonId ?? b.id;
    final canJoin = viewModel.canJoin(lesson);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        NextLessonSummary(lesson: lesson, now: viewModel.now()),
        SlideToConfirm(
          label: l10n.todaySlideJoin,
          tone: SlideToConfirmTone.lamp,
          disabledReason: canJoin ? null : l10n.lessonJoinWindowNote,
          onConfirm: () async => context.push(AppRoute.classroom(lessonId)),
        ),
        // The slider is dimmed outside the join window: say why on screen,
        // not only to screen readers.
        if (!canJoin)
          ExcludeSemantics(
            child: Row(
              spacing: UsaydSpace.s6,
              children: [
                Icon(
                  UsaydIcons.info,
                  size: UsaydSize.iconS,
                  color: context.onNight ? c.lamp : c.txAccent,
                ),
                Expanded(
                  child: Text(
                    l10n.lessonJoinWindowNote,
                    style: context.type.caption.copyWith(
                      color: context.surfaceTx2,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

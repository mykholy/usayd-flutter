part of '../teacher_today_screen.dart';

class _TeacherDayBody extends StatelessWidget {
  const _TeacherDayBody({required this.view, required this.viewModel});

  final TeacherDayView view;
  final TeacherTodayViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = viewModel.nextLesson(view);
    final offset = context.fmt.offsetLabel(sl<Clock>().nowUtc(), view.zoneId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        _LearnersSummaryCard(
          view: view,
          minutesToFirst: viewModel.minutesToFirst(view),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TimezoneChip(
            city: context.cityFor(view.zoneId),
            offset: offset,
          ),
        ),
        if (view.lessons.isNotEmpty)
          UsaydCard(
            title: l10n.teacherTodayCard,
            icon: UsaydIcons.calendarClock,
            child: Column(
              children: [
                for (var i = 0; i < view.lessons.length; i++)
                  _TeacherLessonRow(
                    lesson: view.lessons[i],
                    zoneId: view.zoneId,
                    isNext: identical(view.lessons[i], next),
                    last: i == view.lessons.length - 1,
                  ),
              ],
            ),
          ),
        for (final r in view.pendingReports) _PendingReportCard(report: r),
      ],
    );
  }
}

part of '../schedule_screen.dart';

/// Night hero: the next lesson in glass (same card as Today) and the zone
/// every time on this screen is shown in.
class _ScheduleHero extends StatelessWidget {
  const _ScheduleHero({required this.viewModel});

  final ScheduleViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        GenericCubit<ScheduleView?>,
        GenericCubitState<ScheduleView?>
      >(
        bloc: viewModel.schedule,
        builder: (context, state) {
          final view = state.data;
          if (view == null) return const SizedBox.shrink();
          final now = sl<Clock>().nowUtc();
          final next = view.upcoming.firstOrNull;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s12,
            children: [
              if (next != null)
                NextLessonSummary(lesson: next, now: now, showOffset: false),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TimezoneChip(
                  city: context.cityFor(view.zoneId),
                  offset: context.fmt.offsetLabel(now, view.zoneId),
                  onNight: context.onNight,
                ),
              ),
            ],
          );
        },
      );
}

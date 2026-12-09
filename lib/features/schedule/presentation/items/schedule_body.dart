part of '../schedule_screen.dart';

/// Upcoming / Past switch, then the agenda: one card per lesson, the next
/// one marked by its night date leaf, then booking.
class _ScheduleBody extends StatelessWidget {
  const _ScheduleBody({
    required this.view,
    required this.viewModel,
    required this.onBook,
  });

  final ScheduleView view;
  final ScheduleViewModel viewModel;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
      bloc: viewModel.showUpcoming,
      builder: (context, state) {
        final upcoming = state.data;
        final items = upcoming ? view.upcoming : view.past;
        final fmt = context.fmt;
        _LeafTone toneAt(int i) => !upcoming
            ? _LeafTone.past
            : i == 0
            ? _LeafTone.next
            : _LeafTone.upcoming;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            const SampleDataTag(),
            SegmentedControl<bool>(
              expand: true,
              options: [
                SegmentOption(
                  value: true,
                  label: l10n.scheduleUpcoming,
                  icon: UsaydIcons.calendarClock,
                  badge: fmt.count(view.upcoming.length),
                ),
                SegmentOption(
                  value: false,
                  label: l10n.schedulePast,
                  icon: UsaydIcons.history,
                  badge: fmt.count(view.past.length),
                ),
              ],
              selected: upcoming,
              onChanged: viewModel.selectUpcoming,
            ),
            if (items.isEmpty)
              StatePanel(
                kind: StatePanelKind.empty,
                title: upcoming ? l10n.scheduleEmpty : l10n.schedulePastEmpty,
              )
            else
              Semantics(
                container: true,
                label: upcoming ? l10n.scheduleUpcoming : l10n.schedulePast,
                explicitChildNodes: true,
                // Rebuilds when a join window opens or closes.
                child:
                    BlocBuilder<
                      GenericCubit<DateTime>,
                      GenericCubitState<DateTime>
                    >(
                      bloc: viewModel.now,
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: UsaydSpace.s12,
                        children: [
                          for (var i = 0; i < items.length; i++)
                            RiseIn(
                              index: i,
                              child: _LessonCard(
                                entry: items[i],
                                zoneId: view.zoneId,
                                tone: toneAt(i),
                                viewModel: viewModel,
                              ),
                            ),
                        ],
                      ),
                    ),
              ),
            if (sl<FeatureFlags>().lessonChangesV1 && upcoming)
              CreditsLeftCard(zoneId: view.zoneId, refreshOn: view),
            UsaydButton(
              label: l10n.scheduleBook,
              icon: UsaydIcons.calendarPlus,
              expand: true,
              onPressed: onBook,
            ),
          ],
        );
      },
    );
  }
}

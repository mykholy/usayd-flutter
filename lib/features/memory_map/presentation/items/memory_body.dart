part of '../memory_map_screen.dart';

class _MemoryBody extends StatelessWidget {
  const _MemoryBody({required this.view});

  final MemoryMapView view;

  static MemoryCellState _cell(JuzStatus s) => switch (s) {
    JuzStatus.verified => MemoryCellState.verified,
    JuzStatus.reviewDue => MemoryCellState.reviewDue,
    JuzStatus.inProgress => MemoryCellState.inProgress,
    JuzStatus.strengthen => MemoryCellState.strengthen,
    JuzStatus.notStarted => MemoryCellState.notStarted,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final due = view.firstReviewDue;
    void review() => context.push(AppRoute.web(WebDestination.revision));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        const _MemoryLegend(),
        MemoryMapGrid(
          cells: [
            for (final j in view.juz)
              MemoryCellData(
                label: l10n.memoryJuz(fmt.count(j.juz)),
                stateLabel: _MemoryLegend.labelFor(l10n, j.status),
                state: _cell(j.status),
                onTap: review,
              ),
          ],
        ),
        if (due != null) _ReviewDueCard(juz: due.juz, onReview: review),
      ],
    );
  }
}

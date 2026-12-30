part of '../booking_screen.dart';

/// Lesson type, day and time. Full and past slots stay visible, disabled.
class _Choose extends StatelessWidget {
  const _Choose(this.viewModel, this.options, this.state);

  final BookingViewModel viewModel;
  final BookingOptions options;
  final BookingState state;

  Widget _heading(BuildContext context, String text) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        const SampleDataTag(),
        Text(
          options.teacherName,
          style: context.type.title.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(context.fmt.digits(l10n.bookCreditsLeft(options.creditsLeft))),
        if (state.problem == BookingProblem.slotTaken)
          InlineAlert(tone: AlertTone.warn, title: l10n.bookSlotTaken),
        if (state.problem == BookingProblem.noCredits) ...[
          InlineAlert(
            tone: AlertTone.warn,
            title: l10n.bookNoCredits,
            body: context.isChildAccount ? l10n.bookAskGuardian : null,
          ),
          if (!context.isChildAccount)
            UsaydButton(
              label: l10n.bookSeePlans,
              variant: UsaydButtonVariant.secondary,
              expand: true,
              onPressed: () => unawaited(context.push(AppRoute.plans)),
            ),
        ],
        _heading(context, l10n.bookLesson),
        Wrap(
          spacing: UsaydSpace.s8,
          runSpacing: UsaydSpace.s8,
          children: [
            for (final t in options.types)
              ChoicePill(
                key: ValueKey('book-type-${t.id}'),
                label: context.loc(t.title),
                sub: context.fmt.digits(l10n.bookLength(t.minutes, t.credits)),
                selected: state.type?.id == t.id,
                onTap: () => unawaited(viewModel.chooseType(t)),
              ),
          ],
        ),
        BlocBuilder<
          GenericCubit<List<TeacherSlot>?>,
          GenericCubitState<List<TeacherSlot>?>
        >(
          bloc: viewModel.slots,
          builder: (context, _) => CubitStateView<List<TeacherSlot>>(
            cubit: viewModel.slots,
            skeleton: SkeletonLayout.rows,
            onRetry: viewModel.load,
            data: (all) => _times(context, all),
          ),
        ),
      ],
    );
  }

  Widget _times(BuildContext context, List<TeacherSlot> all) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final zone = options.learnerZoneId;
    final days = slotsByDay(all, zone);
    if (days.isEmpty) return InlineAlert(title: l10n.bookNoSlot);
    final day = days.containsKey(state.day) ? state.day! : days.keys.first;
    final slots = days[day]!;
    final first = slots.first.startUtc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        _heading(context, l10n.bookDay),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: UsaydSpace.s8,
            children: [
              for (final entry in days.entries)
                ChoicePill(
                  key: ValueKey('book-day-${entry.key.toIso8601String()}'),
                  label: fmt.shortDate(entry.value.first.startUtc, zone),
                  selected: entry.key == day,
                  onTap: () => viewModel.chooseDay(entry.key),
                ),
            ],
          ),
        ),
        _heading(context, l10n.bookTime),
        Wrap(
          spacing: UsaydSpace.s8,
          runSpacing: UsaydSpace.s8,
          children: [
            for (final s in slots)
              ChoicePill(
                key: ValueKey('book-slot-${s.startUtc.toIso8601String()}'),
                label: fmt.time(s.startUtc, zone),
                sub: l10n.bookTeacherTime(
                  fmt.time(s.startUtc, options.teacherZoneId),
                ),
                selected: state.slot?.startUtc == s.startUtc,
                onTap: s.openAt(viewModel.nowUtc)
                    ? () => viewModel.chooseSlot(s)
                    : null,
              ),
          ],
        ),
        TimezoneChip(
          city: context.cityFor(zone),
          offset: fmt.offsetLabel(first, zone),
        ),
      ],
    );
  }
}

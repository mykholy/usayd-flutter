part of '../consultation_booking_screen.dart';

/// Day, hour, time-zone note and question for one booking.
class _BookingBody extends StatelessWidget {
  const _BookingBody({
    required this.setup,
    required this.viewModel,
    required this.question,
  });

  final BookingSetup setup;
  final ConsultationBookingViewModel viewModel;
  final TextEditingController question;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s20,
      children: [
        const SampleDataTag(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: UsaydSpace.s2,
          children: [
            Text(
              setup.teacher.name,
              style: context.type.title.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              context.loc(setup.teacher.specialties),
              style: context.type.bodyS.copyWith(color: c.tx2),
            ),
          ],
        ),
        _BookingLengths(setup: setup, viewModel: viewModel),
        BlocBuilder<
          GenericCubit<List<ConsultationSlot>?>,
          GenericCubitState<List<ConsultationSlot>?>
        >(
          bloc: viewModel.slots,
          builder: (context, state) {
            final days = viewModel.slotsByDay(setup.zoneId);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s12,
              children: [
                BlocBuilder<
                  GenericCubit<BookingOutcome>,
                  GenericCubitState<BookingOutcome>
                >(
                  bloc: viewModel.outcome,
                  builder: (context, out) =>
                      out.data == BookingOutcome.slotTaken
                      ? InlineAlert(
                          tone: AlertTone.warn,
                          title: l10n.consultationSlotTakenTitle,
                          body: l10n.consultationSlotTakenBody,
                        )
                      : const SizedBox.shrink(),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.consultationDayTitle,
                    style: context.type.h3.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (days.isEmpty)
                  Text(
                    l10n.consultationNoSlot,
                    style: context.type.bodyS.copyWith(color: c.tx2),
                  )
                else
                  _BookingDayStrip(
                    setup: setup,
                    days: days,
                    viewModel: viewModel,
                  ),
                _Hours(setup: setup, days: days, viewModel: viewModel),
              ],
            );
          },
        ),
        UsaydTextField(
          label: l10n.consultationQuestionLabel,
          hint: l10n.consultationQuestionHint,
          controller: question,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
        ),
      ],
    );
  }
}

/// Hours of the chosen day; taken hours stay visible but disabled.
class _Hours extends StatelessWidget {
  const _Hours({
    required this.setup,
    required this.days,
    required this.viewModel,
  });

  final BookingSetup setup;
  final Map<DateTime, List<ConsultationSlot>> days;
  final ConsultationBookingViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    return BlocBuilder<
      GenericCubit<BookingSelection>,
      GenericCubitState<BookingSelection>
    >(
      bloc: viewModel.selection,
      builder: (context, state) {
        final sel = state.data;
        final slots = sel.day == null ? null : days[sel.day];
        if (slots == null) return const SizedBox.shrink();
        final first = slots.first.startUtc;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s10,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.consultationHourTitle,
                style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              children: [
                for (final s in slots)
                  _BookingPill(
                    key: ValueKey(
                      'consult-hour-${s.startUtc.toIso8601String()}',
                    ),
                    label: fmt.time(s.startUtc, setup.zoneId),
                    semanticsLabel: s.taken
                        ? l10n.consultationHourTaken(
                            fmt.time(s.startUtc, setup.zoneId),
                          )
                        : fmt.time(s.startUtc, setup.zoneId),
                    selected: sel.slot?.startUtc == s.startUtc,
                    onTap: s.taken ? null : () => viewModel.chooseSlot(s),
                  ),
              ],
            ),
            TimezoneChip(
              city: context.cityFor(setup.zoneId),
              offset: fmt.offsetLabel(first, setup.zoneId),
            ),
            Text(
              l10n.consultationZoneNote(
                context.cityFor(setup.zoneId),
                UsaydFormat.ltr(fmt.offsetLabel(first, setup.zoneId)),
              ),
              style: context.type.caption.copyWith(color: context.tokens.tx2),
            ),
          ],
        );
      },
    );
  }
}

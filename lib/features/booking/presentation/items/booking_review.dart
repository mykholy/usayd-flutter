part of '../booking_screen.dart';

/// The summary before booking: what, when, the credits and the rules.
class _Review extends StatelessWidget {
  const _Review(this.viewModel, this.options, this.state);

  final BookingViewModel viewModel;
  final BookingOptions options;
  final BookingState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final type = state.type!;
    final start = state.slot!.startUtc;
    final zone = options.learnerZoneId;
    final note = options.cancellationNote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        const SampleDataTag(),
        if (state.problem == BookingProblem.failed)
          InlineAlert(tone: AlertTone.err, title: l10n.bookFailed),
        Semantics(
          header: true,
          child: Text(l10n.bookReviewTitle, style: context.type.h2),
        ),
        UsaydCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s8,
            children: [
              Text(options.teacherName, style: context.type.title),
              Text(context.loc(type.title)),
              Text(fmt.digits(l10n.bookLength(type.minutes, type.credits))),
              Text('${fmt.shortDate(start, zone)} · ${fmt.time(start, zone)}'),
              Text(
                l10n.bookTeacherTime(fmt.time(start, options.teacherZoneId)),
              ),
              TimezoneChip(
                city: context.cityFor(zone),
                offset: fmt.offsetLabel(start, zone),
              ),
            ],
          ),
        ),
        if (note != null) InlineAlert(title: context.loc(note)),
        UsaydButton(
          label: l10n.bookChange,
          variant: UsaydButtonVariant.ghost,
          onPressed: state.step == BookingStep.sending
              ? null
              : viewModel.change,
        ),
      ],
    );
  }
}

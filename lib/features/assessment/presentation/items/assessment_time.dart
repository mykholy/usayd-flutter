part of '../assessment_screen.dart';

/// Step 2: free times in the learner's zone, with the teacher's on each.
class _Time extends StatelessWidget {
  const _Time(this.viewModel, this.form, this.state);

  final AssessmentViewModel viewModel;
  final AssessmentForm form;
  final AssessmentState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final zone = form.learnerZoneId;
    final slots = state.slots;
    final now = sl<Clock>().nowUtc();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        if (state.problem == AssessmentProblem.slotTaken)
          InlineAlert(tone: AlertTone.warn, title: l10n.assessSlotTaken),
        if (state.problem == AssessmentProblem.failed) ...[
          InlineAlert(tone: AlertTone.warn, title: l10n.assessFailed),
          UsaydButton(
            label: l10n.stateRetry,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: () => unawaited(viewModel.showTimes()),
          ),
        ],
        if (state.loading) const SkeletonView(count: 2),
        if (slots != null && viewModel.noFreeSlot) ...[
          InlineAlert(title: l10n.assessNoTimes),
          if (state.waitlisted)
            InlineAlert(tone: AlertTone.ok, title: l10n.assessWaitlisted)
          else
            UsaydButton(
              key: const ValueKey('assess-waitlist'),
              label: l10n.assessWaitlist,
              expand: true,
              onPressed: () => unawaited(viewModel.joinWaitlist()),
            ),
        ] else if (slots != null) ...[
          Wrap(
            spacing: UsaydSpace.s8,
            runSpacing: UsaydSpace.s8,
            children: [
              for (final s in slots)
                ChoicePill(
                  key: ValueKey('assess-slot-${s.id}'),
                  label:
                      '${fmt.shortDate(s.startUtc, zone)} · '
                      '${fmt.time(s.startUtc, zone)}',
                  sub: l10n.bookTeacherTime(
                    fmt.time(s.startUtc, s.teacherZoneId),
                  ),
                  selected: state.slot?.id == s.id,
                  onTap: s.openAt(now) ? () => viewModel.pick(s) : null,
                ),
            ],
          ),
          if (slots.isNotEmpty)
            TimezoneChip(
              city: context.cityFor(zone),
              offset: fmt.offsetLabel(slots.first.startUtc, zone),
            ),
          UsaydButton(
            key: const ValueKey('assess-next'),
            label: l10n.assessContinue,
            size: UsaydButtonSize.lg,
            expand: true,
            onPressed: state.slot == null ? null : viewModel.next,
          ),
        ],
      ],
    );
  }
}

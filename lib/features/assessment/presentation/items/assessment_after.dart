part of '../assessment_screen.dart';

/// Steps 3 and 4: the contact channel, then the summary.
class _Confirm extends StatelessWidget {
  const _Confirm(this.viewModel, this.form, this.state);

  final AssessmentViewModel viewModel;
  final AssessmentForm form;
  final AssessmentState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final zone = form.learnerZoneId;
    final slot = state.slot;
    final contact = state.step == AssessmentStep.contact;
    final sending = state.step == AssessmentStep.sending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        if (state.problem == AssessmentProblem.checkFailed)
          InlineAlert(tone: AlertTone.warn, title: l10n.assessCheckFailed),
        if (state.problem == AssessmentProblem.failed)
          InlineAlert(tone: AlertTone.warn, title: l10n.assessFailed),
        _Heading(l10n.assessContact),
        // An address or a number reads left to right in both languages.
        Text(
          form.contact,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.start,
        ),
        if (!contact && slot != null)
          InlineAlert(
            title:
                '${fmt.shortDate(slot.startUtc, zone)} · '
                '${fmt.time(slot.startUtc, zone)}',
            body: l10n.assessNoPay,
          ),
        UsaydButton(
          key: ValueKey(contact ? 'assess-next' : 'assess-confirm'),
          label: contact ? l10n.assessContinue : l10n.assessConfirm,
          size: UsaydButtonSize.lg,
          expand: true,
          loading: sending,
          onPressed: sending
              ? null
              : contact
              ? viewModel.next
              : () => unawaited(viewModel.confirm()),
        ),
      ],
    );
  }
}

class _Booked extends StatefulWidget {
  const _Booked(this.booking);

  final AssessmentBooking booking;

  @override
  State<_Booked> createState() => _BookedState();
}

class _BookedState extends State<_Booked> {
  CalendarOutcome? outcome;
  bool adding = false;

  Future<void> add() async {
    final b = widget.booking;
    setState(() => adding = true);
    final result = await sl<LessonCalendar>().add([
      CalendarEntry(
        lessonId: b.id,
        teacherName: b.teacherName,
        startUtc: b.startUtc,
        minutes: b.minutes,
      ),
    ]);
    if (!mounted) return;
    setState(() {
      outcome = result;
      adding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final b = widget.booking;
    return Column(
      key: const ValueKey('assess-booked'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        InlineAlert(
          tone: AlertTone.ok,
          title: l10n.assessBooked,
          body:
              '${b.teacherName} · '
              '${context.fmt.shortDate(b.startUtc, b.learnerZoneId)} · '
              '${context.fmt.time(b.startUtc, b.learnerZoneId)}',
        ),
        if (outcome != null)
          Semantics(
            liveRegion: true,
            child: InlineAlert(title: l10n.bookCalendar(outcome!.name)),
          ),
        if (outcome != CalendarOutcome.added)
          UsaydButton(
            label: l10n.bookAddCalendar,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            loading: adding,
            onPressed: adding ? null : () => unawaited(add()),
          ),
        UsaydButton(
          label: l10n.bookToSchedule,
          expand: true,
          onPressed: () => context.go(AppRoute.schedule),
        ),
      ],
    );
  }
}

/// After the session: the teacher's recommendation, and the way to its plan.
class _Result extends StatelessWidget {
  const _Result(this.result);

  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: const ValueKey('assess-result'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        InlineAlert(
          tone: AlertTone.ok,
          title: l10n.assessResult,
          body:
              '${context.loc(result.track)} · ${context.loc(result.level)}\n'
              '${result.teacherName}',
        ),
        UsaydButton(
          key: const ValueKey('assess-subscribe'),
          label: l10n.assessSubscribe,
          size: UsaydButtonSize.lg,
          expand: true,
          onPressed: () {
            sl<SubscribeDraft>().recommendedTeacher = (
              planId: result.planId,
              id: result.teacherId,
              name: result.teacherName,
            );
            context.go('${AppRoute.plans}/${result.planId}');
          },
        ),
      ],
    );
  }
}

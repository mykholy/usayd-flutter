part of '../booking_screen.dart';

/// Booked: add it to the calendar or go to the schedule.
class _Done extends StatefulWidget {
  const _Done(this.options, this.state);

  final BookingOptions options;
  final BookingState state;

  @override
  State<_Done> createState() => _DoneState();
}

class _DoneState extends State<_Done> {
  CalendarOutcome? outcome;
  bool adding = false;

  Future<void> add() async {
    final lesson = widget.state.lesson!;
    setState(() => adding = true);
    final result = await sl<LessonCalendar>().add([
      CalendarEntry(
        lessonId: lesson.bookingId,
        teacherName: widget.options.teacherName,
        startUtc: lesson.startUtc,
        minutes: lesson.minutes,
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
    final lesson = widget.state.lesson!;
    final zone = widget.options.learnerZoneId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        InlineAlert(
          tone: AlertTone.ok,
          title: l10n.bookDone,
          body:
              '${widget.options.teacherName} · '
              '${context.fmt.shortDate(lesson.startUtc, zone)} · '
              '${context.fmt.time(lesson.startUtc, zone)}',
        ),
        Text(context.fmt.digits(l10n.bookCreditsLeft(lesson.creditsLeft))),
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

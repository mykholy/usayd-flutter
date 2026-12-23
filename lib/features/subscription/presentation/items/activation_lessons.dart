part of '../activation_screen.dart';

/// The plan, when it renews or ends, the credits and the first lesson.
class _Summary extends StatelessWidget {
  const _Summary({required this.activation, required this.first});

  final Activation activation;
  final BookedLesson? first;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final a = activation;
    final plan = a.planName;
    final term = a.term;
    final zone = context.read<AppPreferencesCubit>().state.data.timezone;
    final f = first;
    final days = f?.startUtc.difference(sl<Clock>().nowUtc()).inDays;
    return UsaydCard(
      key: const ValueKey('activation-summary'),
      title: l10n.activationTitle,
      icon: UsaydIcons.sparkles,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          if (plan != null && term != null)
            Text(
              l10n.activationPlanLine(context.loc(plan), term.label(context)),
              style: context.type.label,
            ),
          if (a.renewsUtc != null)
            Text(
              l10n.activationRenews(fmt.longDate(a.renewsUtc!, zone)),
              style: context.type.body,
            ),
          if (a.endsUtc != null)
            Text(
              l10n.activationEnds(fmt.longDate(a.endsUtc!, zone)),
              style: context.type.body,
            ),
          Text(
            l10n.activationCredits(a.creditsAdded),
            style: context.type.body,
          ),
          if (days != null)
            Text(
              l10n.activationFirstIn(l10n.activationWhen(days < 0 ? 0 : days)),
              key: const ValueKey('activation-first'),
              style: context.type.title.copyWith(fontWeight: FontWeight.w800),
            ),
        ],
      ),
    );
  }
}

/// The booked lessons, with “Add all to calendar” and one per lesson.
class _Lessons extends StatelessWidget {
  const _Lessons({required this.activation, required this.viewModel});

  final Activation activation;
  final ActivationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final zone = context.read<AppPreferencesCubit>().state.data.timezone;
    final lessons = activation.lessons;
    return UsaydCard(
      key: const ValueKey('activation-lessons'),
      title: l10n.activationLessonsTitle,
      icon: UsaydIcons.calendarClock,
      child:
          BlocBuilder<
            GenericCubit<Set<String>>,
            GenericCubitState<Set<String>>
          >(
            bloc: viewModel.inCalendar,
            builder: (context, added) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s8,
              children: [
                for (final (i, lesson) in lessons.indexed)
                  _LessonRow(
                    lesson: lesson,
                    zone: zone,
                    last: i == lessons.length - 1,
                    inCalendar: added.data.contains(lesson.id),
                    onAdd: () => unawaited(viewModel.addOne(lesson)),
                  ),
                UsaydButton(
                  key: const ValueKey('activation-add-all'),
                  label: l10n.activationAddAll,
                  variant: UsaydButtonVariant.secondary,
                  expand: true,
                  onPressed: () => unawaited(viewModel.addAll()),
                ),
                _CalendarNote(viewModel: viewModel),
              ],
            ),
          ),
    );
  }
}

/// What the calendar said, in words; denied also offers the settings.
class _CalendarNote extends StatelessWidget {
  const _CalendarNote({required this.viewModel});

  final ActivationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<CalendarState>,
      GenericCubitState<CalendarState>
    >(
      bloc: viewModel.calendarState,
      builder: (context, s) => switch (s.data) {
        CalendarState.idle || CalendarState.adding => const SizedBox.shrink(),
        CalendarState.added => InlineAlert(
          key: const ValueKey('activation-calendar-note'),
          tone: AlertTone.ok,
          title: l10n.activationCalendarAdded,
        ),
        CalendarState.denied => Column(
          key: const ValueKey('activation-calendar-note'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s8,
          children: [
            InlineAlert(
              tone: AlertTone.warn,
              title: l10n.activationCalendarDenied,
            ),
            UsaydButton(
              key: const ValueKey('activation-open-settings'),
              label: l10n.activationOpenSettings,
              variant: UsaydButtonVariant.secondary,
              expand: true,
              onPressed: () => unawaited(viewModel.openSettings()),
            ),
          ],
        ),
        CalendarState.unavailable => InlineAlert(
          key: const ValueKey('activation-calendar-note'),
          tone: AlertTone.info,
          title: l10n.activationCalendarUnavailable,
        ),
        CalendarState.failed => InlineAlert(
          key: const ValueKey('activation-calendar-note'),
          tone: AlertTone.err,
          title: l10n.activationCalendarFailed,
        ),
      },
    );
  }
}

/// One lesson. Tapping it puts it in the calendar; the icon and the line
/// below say whether it is there (a button with text would not fit at large
/// text sizes).
class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.zone,
    required this.last,
    required this.inCalendar,
    required this.onAdd,
  });

  final BookedLesson lesson;
  final String zone;
  final bool last;
  final bool inCalendar;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final line = l10n.activationLessonLine(lesson.teacherName, lesson.minutes);
    return Semantics(
      button: !inCalendar,
      label: inCalendar ? l10n.activationInCalendar : l10n.activationAddOne,
      child: ListRow(
        key: ValueKey('activation-lesson-${lesson.id}'),
        title:
            '${fmt.longDate(lesson.startUtc, zone)} · '
            '${fmt.time(lesson.startUtc, zone)}',
        subtitle: inCalendar ? '$line · ${l10n.activationInCalendar}' : line,
        showDivider: !last,
        trailing: Icon(
          inCalendar ? UsaydIcons.calendarCheck : UsaydIcons.calendarPlus,
          key: ValueKey('activation-add-${lesson.id}'),
          color: inCalendar ? context.tokens.ok : context.tokens.tx2,
        ),
        onTap: inCalendar ? null : onAdd,
      ),
    );
  }
}

part of '../schedule_builder_screen.dart';

/// Weekdays, a time for each, the start date and the learner's zone.
class _Pattern extends StatelessWidget {
  const _Pattern({
    required this.viewModel,
    required this.setup,
    required this.view,
  });

  final ScheduleBuilderViewModel viewModel;
  final ScheduleSetup setup;
  final ScheduleView view;

  static const _zones = ['Asia/Riyadh', 'Africa/Cairo'];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slots = [...view.pattern.slots]
      ..sort((a, b) => a.weekday.compareTo(b.weekday));
    final start = view.pattern.startDay;
    return UsaydCard(
      title: l10n.scheduleDaysTitle,
      icon: UsaydIcons.calendarClock,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Wrap(
            spacing: UsaydSpace.s8,
            runSpacing: UsaydSpace.s8,
            children: [
              for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                _DayChip(
                  key: ValueKey('schedule-day-$d'),
                  label: weekdayName(context, d),
                  selected: view.pattern.slots.any((s) => s.weekday == d),
                  onTap: () {
                    if (!viewModel.toggleDay(d)) {
                      context.toast.info(
                        l10n.scheduleDaysFull(context.fmt.count(setup.perWeek)),
                      );
                    }
                  },
                ),
            ],
          ),
          for (final s in slots)
            _TimeRow(
              key: ValueKey('schedule-time-${s.weekday}'),
              day: weekdayName(context, s.weekday),
              time: minuteLabel(context, s.minuteOfDay),
              onEarlier: s.minuteOfDay >= 30
                  ? () => viewModel.setTime(s.weekday, s.minuteOfDay - 30)
                  : null,
              onLater: s.minuteOfDay <= 23 * 60
                  ? () => viewModel.setTime(s.weekday, s.minuteOfDay + 30)
                  : null,
            ),
          Row(
            spacing: UsaydSpace.s8,
            children: [
              Expanded(
                child: Text(
                  '${l10n.scheduleStartTitle}: '
                  '${context.fmt.shortDate(start, 'UTC')}',
                  style: context.type.body,
                ),
              ),
              UsaydButton(
                label: l10n.scheduleStartChange,
                variant: UsaydButtonVariant.secondary,
                size: UsaydButtonSize.sm,
                onPressed: () async {
                  final first = DateTime.utc(
                    start.year,
                    start.month,
                    start.day,
                  );
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: start,
                    firstDate: first.isBefore(start) ? first : start,
                    lastDate: start.add(Duration(days: setup.horizonDays)),
                  );
                  if (picked != null) viewModel.setStart(picked);
                },
              ),
            ],
          ),
          Wrap(
            spacing: UsaydSpace.s8,
            runSpacing: UsaydSpace.s8,
            children: [
              for (final z in _zones)
                _DayChip(
                  key: ValueKey('schedule-zone-$z'),
                  label: l10n.commonZoneWithOffset(
                    context.cityFor(z),
                    context.fmt.offsetLabel(view.pattern.startDay, z),
                  ),
                  selected: view.learnerZoneId == z,
                  onTap: () {
                    if (view.learnerZoneId == z) return;
                    viewModel.setZone(z);
                    context.toast.info(
                      l10n.scheduleZoneChanged(context.cityFor(z)),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A pill that is on or off, announced as a selected button.
class _DayChip extends StatelessWidget {
  const _DayChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          alignment: Alignment.center,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: UsaydSpace.s14,
            vertical: UsaydSpace.s8,
          ),
          decoration: BoxDecoration(
            color: selected ? c.bgBrand : c.bgRaised,
            borderRadius: BorderRadius.circular(UsaydRadius.full),
            border: Border.all(color: selected ? c.bgBrand : c.lineStrong),
          ),
          child: Text(
            label,
            style: context.type.label.copyWith(
              color: selected ? c.txOnBrand : c.tx,
            ),
          ),
        ),
      ),
    );
  }
}

/// “Mon  ‹ 7:00 PM ›”: the time moves by half an hour.
class _TimeRow extends StatelessWidget {
  const _TimeRow({
    super.key,
    required this.day,
    required this.time,
    required this.onEarlier,
    required this.onLater,
  });

  final String day;
  final String time;
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      spacing: UsaydSpace.s8,
      children: [
        SizedBox(width: 64, child: Text(day, style: context.type.label)),
        IconButton(
          tooltip: l10n.scheduleEarlier,
          onPressed: onEarlier,
          icon: const Icon(UsaydIcons.chevronLeft),
        ),
        Expanded(
          child: Text(
            time,
            textAlign: TextAlign.center,
            style: context.type.body,
          ),
        ),
        IconButton(
          tooltip: l10n.scheduleLater,
          onPressed: onLater,
          icon: const Icon(UsaydIcons.chevronRight),
        ),
      ],
    );
  }
}

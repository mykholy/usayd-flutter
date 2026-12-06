part of '../consultation_booking_screen.dart';

/// The next days as a horizontal strip; a day with no free hour is disabled.
class _BookingDayStrip extends StatelessWidget {
  const _BookingDayStrip({
    required this.setup,
    required this.days,
    required this.viewModel,
  });

  final BookingSetup setup;
  final ConsultationBookingViewModel viewModel;
  final Map<DateTime, List<ConsultationSlot>> days;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final vm = context
        .findAncestorStateOfType<_ConsultationBookingScreenState>()!
        .viewModel;
    return BlocBuilder<
      GenericCubit<BookingSelection>,
      GenericCubitState<BookingSelection>
    >(
      bloc: vm.selection,
      builder: (context, sel) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          spacing: UsaydSpace.s8,
          children: [
            for (final e in days.entries)
              _DayTile(
                key: ValueKey('consult-day-${e.key.toIso8601String()}'),
                parts: context.fmt.dateParts(
                  e.value.first.startUtc,
                  setup.zoneId,
                ),
                selected: sel.data.day == e.key,
                enabled: e.value.any((s) => !s.taken),
                color: c,
                onTap: () => vm.chooseDay(e.key),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    super.key,
    required this.parts,
    required this.selected,
    required this.enabled,
    required this.color,
    required this.onTap,
  });

  final ({String weekday, String day, String month}) parts;
  final bool selected;
  final bool enabled;
  final UsaydColors color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = color;
    final fg = selected ? c.txOnBrand : (enabled ? c.tx : c.tx2);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: '${parts.weekday} ${parts.day} ${parts.month}',
      excludeSemantics: true,
      child: Material(
        color: selected ? c.act : c.bgRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(UsaydRadius.lg),
          side: BorderSide(color: selected ? c.act : c.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(UsaydRadius.lg),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: UsaydSpace.s14,
              vertical: UsaydSpace.s10,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  parts.weekday,
                  style: context.type.caption.copyWith(color: fg),
                ),
                Text(
                  parts.day,
                  style: context.type.h3.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  parts.month,
                  style: context.type.caption.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

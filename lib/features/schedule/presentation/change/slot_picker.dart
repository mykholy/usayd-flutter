import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/context_format.dart';

/// Free times from the server, grouped by day in the learner's zone. The
/// app offers only what the server listed.
class SlotPicker extends StatelessWidget {
  const SlotPicker({
    super.key,
    required this.slots,
    required this.zoneId,
    required this.selected,
    required this.onSelect,
  });

  final List<DateTime> slots;
  final String zoneId;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final days = <String, List<DateTime>>{};
    for (final s in slots) {
      days.putIfAbsent(fmt.longDate(s, zoneId), () => []).add(s);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        for (final day in days.entries)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s6,
            children: [
              Semantics(
                header: true,
                child: Text(
                  day.key,
                  style: context.type.label.copyWith(
                    color: context.tokens.tx2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Wrap(
                spacing: UsaydSpace.s8,
                runSpacing: UsaydSpace.s8,
                children: [
                  for (final slot in day.value)
                    _SlotPill(
                      key: ValueKey('slot-${slot.toIso8601String()}'),
                      label: fmt.time(slot, zoneId),
                      selected: slot == selected,
                      onTap: () => onSelect(slot),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _SlotPill extends StatelessWidget {
  const _SlotPill({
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
      child: Material(
        color: selected ? c.act : c.bgRaised,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? c.act : c.line),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: UsaydSize.platformTouchMin,
              minWidth: 76,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: UsaydSpace.s16,
                vertical: UsaydSpace.s8,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: context.type.label.copyWith(
                    color: selected ? c.txOnBrand : c.tx,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

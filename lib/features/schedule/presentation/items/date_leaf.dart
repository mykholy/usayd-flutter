part of '../schedule_screen.dart';

/// How strongly a lesson's date leaf stands out.
enum _LeafTone { next, upcoming, past }

/// Calendar leaf (weekday · day · month) at the start of a lesson card.
/// The day uses the Naskh display face; the next lesson's leaf is night
/// with a lamp numeral. Spoken as the full date.
class _DateLeaf extends StatelessWidget {
  const _DateLeaf({
    required this.start,
    required this.zoneId,
    required this.tone,
  });

  final DateTime start;
  final String zoneId;
  final _LeafTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final fmt = context.fmt;
    final parts = fmt.dateParts(start, zoneId);
    final (bg, ink, numeral) = switch (tone) {
      _LeafTone.next => (c.bgBrand, c.txOnBrand2, c.lamp),
      _LeafTone.upcoming => (c.bgBrandSoft, c.tx2, c.txBrand),
      _LeafTone.past => (c.bgSubtle, c.tx2, c.tx2),
    };
    return Semantics(
      label: fmt.longDate(start, zoneId),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 64),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(UsaydRadius.md),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: UsaydSpace.s8,
              vertical: UsaydSpace.s8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  parts.weekday,
                  style: context.type.labelS.copyWith(color: ink),
                ),
                Text(
                  parts.day,
                  style: context.type.h2.copyWith(color: numeral, height: 1.2),
                ),
                Text(
                  parts.month,
                  style: context.type.caption.copyWith(color: ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

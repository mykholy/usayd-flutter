part of '../kids_path.dart';

/// Station card beside the road. Mastered: raised + green chip. Current:
/// lamp-edged accent card, larger title, “You are here” chip and the
/// action. Upcoming: quiet subtle card with a lock chip.
class _StationCard extends StatelessWidget {
  const _StationCard({required this.station, this.action});

  final KidsStation station;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final current = station.state == KidsStationState.current;
    final upcoming = station.state == KidsStationState.upcoming;
    final (bg, border, borderWidth) = switch (station.state) {
      KidsStationState.mastered => (c.bgRaised, c.line, 1.0),
      KidsStationState.current => (c.bgAccentSoft, c.lamp, 2.0),
      KidsStationState.upcoming => (c.bgSubtle, c.bgSubtle, 1.0),
    };
    final (tone, icon) = switch (station.state) {
      KidsStationState.mastered => (ChipTone.ok, UsaydIcons.check),
      KidsStationState.current => (ChipTone.lamp, UsaydIcons.star),
      KidsStationState.upcoming => (ChipTone.neutral, UsaydIcons.lock),
    };
    final act = action;
    return Container(
      padding: const EdgeInsets.all(UsaydSpace.s14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(context.mode.cardRadius),
        border: Border.all(color: border, width: borderWidth),
        boxShadow: current ? c.sh1 : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: UsaydSpace.s8,
        children: [
          ExcludeSemantics(
            child: Text(
              station.title,
              style: (current ? t.h3 : t.title).copyWith(
                color: upcoming ? c.tx2 : c.tx,
              ),
            ),
          ),
          ExcludeSemantics(
            child: StatusChip(label: station.subtitle, tone: tone, icon: icon),
          ),
          if (act != null) SizedBox(width: double.infinity, child: act),
        ],
      ),
    );
  }
}

/// Last stop: the finish treasure and the badge promise.
class _FinishCard extends StatelessWidget {
  const _FinishCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Container(
      padding: const EdgeInsets.all(UsaydSpace.s14),
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: BorderRadius.circular(context.mode.cardRadius),
        border: Border.all(color: c.line),
      ),
      child: child,
    );
  }
}

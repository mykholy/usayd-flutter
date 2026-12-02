part of '../today_screen.dart';

/// Shortcuts (`.z-grid`): six zellige tiles, three per row, equal heights.
class _ShortcutsGrid extends StatelessWidget {
  const _ShortcutsGrid();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      HomeShortcutTile(
        label: l10n.homeShortcutReview,
        icon: UsaydIcons.refreshCw,
        tone: HomeTone.warn,
        onTap: () => context.push(AppRoute.web(WebDestination.revision)),
      ),
      HomeShortcutTile(
        label: l10n.homeShortcutMemory,
        icon: UsaydIcons.map,
        tone: HomeTone.info,
        onTap: () => context.go(AppRoute.memory),
      ),
      HomeShortcutTile(
        label: l10n.homeShortcutCoach,
        icon: UsaydIcons.sparkles,
        tone: HomeTone.ai,
        onTap: () => context.go(AppRoute.coach),
      ),
      HomeShortcutTile(
        label: l10n.homeShortcutExam,
        icon: UsaydIcons.fileCheck,
        tone: HomeTone.clay,
        onTap: () => context.push(AppRoute.exam('attempt-sample')),
      ),
      HomeShortcutTile(
        label: l10n.homeShortcutLessons,
        icon: UsaydIcons.calendarDays,
        tone: HomeTone.brand,
        onTap: () => context.go(AppRoute.schedule),
      ),
      HomeShortcutTile(
        label: l10n.homeShortcutChallenges,
        icon: UsaydIcons.trophy,
        tone: HomeTone.ok,
        onTap: () => context.go(AppRoute.competition),
      ),
    ];
    return HomeSection(
      title: l10n.homeShortcuts,
      child: Column(
        spacing: UsaydSpace.s10,
        children: [
          for (var r = 0; r < tiles.length; r += 3)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s10,
                children: [
                  for (final t in tiles.skip(r).take(3)) Expanded(child: t),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

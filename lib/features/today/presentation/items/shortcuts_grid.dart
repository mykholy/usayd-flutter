part of '../today_screen.dart';

/// Shortcuts as a two-column bento: six coloured tiles (yellow, sky, mint,
/// blush, ink, butter) in equal-height pairs. Today's review carries the
/// number of reviews due.
class _ShortcutsGrid extends StatelessWidget {
  const _ShortcutsGrid({required this.dueRevisions});

  final int dueRevisions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      HomeShortcutTile(
        label: l10n.homeShortcutReview,
        subtitle: dueRevisions > 0
            ? l10n.homeDueRevisions(
                dueRevisions,
                context.fmt.count(dueRevisions),
              )
            : null,
        icon: UsaydIcons.refreshCw,
        tone: HomeTone.lamp,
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
        tone: HomeTone.ink,
        onTap: () => context.go(AppRoute.schedule),
      ),
      HomeShortcutTile(
        label: l10n.homeShortcutChallenges,
        icon: UsaydIcons.trophy,
        tone: HomeTone.warn,
        onTap: () => context.go(AppRoute.competition),
      ),
    ];
    return HomeSection(
      title: l10n.homeShortcuts,
      child: Column(
        spacing: UsaydSpace.s12,
        children: [
          for (var r = 0; r < tiles.length; r += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s12,
                children: [
                  for (final t in tiles.skip(r).take(2)) Expanded(child: t),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

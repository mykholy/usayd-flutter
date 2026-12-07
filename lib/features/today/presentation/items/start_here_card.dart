part of '../today_screen.dart';

/// “Start here” on an ink card: a handwritten yellow kicker, the task in
/// bold white and a yellow progress bar.
class _StartHereCard extends StatelessWidget {
  const _StartHereCard({required this.task});

  final WirdTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final progress = task.progress;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        UsaydSpace.s20,
        UsaydSpace.s16,
        UsaydSpace.s20,
        UsaydSpace.s20,
      ),
      decoration: BoxDecoration(
        color: c.bgBrand,
        borderRadius: BorderRadius.circular(context.mode.cardRadius),
        border: c.isDark ? Border.all(color: c.line) : null,
      ),
      child: SurfaceTone(
        night: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: UsaydSpace.s14,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s6,
                children: [
                  Text(
                    l10n.todayStartHere,
                    style: context.type.hand.copyWith(color: c.lamp),
                  ),
                  Text(
                    l10n.todayStartTask(
                      context.loc(task.surah),
                      fmt.count(task.fromAyah),
                      fmt.count(task.toAyah),
                      fmt.count(task.minutes ?? 0),
                    ),
                    style: context.type.h3.copyWith(color: c.txOnBrand),
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: UsaydSpace.s6),
                    ProgressBar(
                      value: progress,
                      label: l10n.commonProgress,
                      onNight: true,
                    ),
                  ],
                ],
              ),
            ),
            DoodleBadge(
              icon: UsaydIcons.bookOpen,
              blob: c.lamp.withValues(alpha: 0.2),
              size: 56,
              color: c.lamp,
            ),
          ],
        ),
      ),
    );
  }
}

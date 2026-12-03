part of '../today_screen.dart';

/// “Start here · Review Al-Mulk 1–10 · 10 min” with progress.
class _StartHereCard extends StatelessWidget {
  const _StartHereCard({required this.task});

  final WirdTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final progress = task.progress;
    return UsaydCard(
      variant: UsaydCardVariant.featured,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          Text(
            l10n.todayStartHere,
            style: context.type.caption.copyWith(color: context.tokens.tx2),
          ),
          Text(
            l10n.todayStartTask(
              context.loc(task.surah),
              fmt.count(task.fromAyah),
              fmt.count(task.toAyah),
              fmt.count(task.minutes ?? 0),
            ),
            style: context.type.title,
          ),
          if (progress != null)
            ProgressBar(value: progress, label: l10n.commonProgress, ok: true),
        ],
      ),
    );
  }
}

part of '../memory_map_screen.dart';

/// Legend chips (colour + text, never colour alone).
class _MemoryLegend extends StatelessWidget {
  const _MemoryLegend();

  static String labelFor(AppLocalizations l10n, JuzStatus s) => switch (s) {
    JuzStatus.verified => l10n.memoryVerified,
    JuzStatus.reviewDue => l10n.memoryReviewDue,
    JuzStatus.inProgress => l10n.memoryInProgress,
    JuzStatus.strengthen => l10n.memoryStrengthen,
    JuzStatus.notStarted => l10n.memoryNotStarted,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const tones = {
      JuzStatus.verified: ChipTone.ok,
      JuzStatus.reviewDue: ChipTone.warn,
      JuzStatus.inProgress: ChipTone.info,
      JuzStatus.strengthen: ChipTone.clay,
      JuzStatus.notStarted: ChipTone.neutral,
    };
    return Wrap(
      spacing: UsaydSpace.s8,
      runSpacing: UsaydSpace.s8,
      children: [
        for (final e in tones.entries)
          StatusChip(label: labelFor(l10n, e.key), tone: e.value),
      ],
    );
  }
}

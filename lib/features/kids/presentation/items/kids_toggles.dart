part of '../kids_me_screen.dart';

/// Read instructions aloud (TTS interface only) and celebration sounds
/// (off by default). Whole row toggles; state is announced.
class _KidsToggles extends StatelessWidget {
  const _KidsToggles({required this.viewModel, required this.settings});

  final KidsMeViewModel viewModel;
  final KidsMeSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    StatusChip chip(bool on) => StatusChip(
      label: on ? l10n.commonOn : l10n.commonOff,
      tone: on ? ChipTone.ok : ChipTone.neutral,
    );
    return UsaydCard(
      child: Column(
        children: [
          ListRow(
            leadingIcon: UsaydIcons.volume2,
            title: l10n.kidsReadAloud,
            subtitle: l10n.kidsReadAloudSub,
            toggled: settings.readAloud,
            trailing: chip(settings.readAloud),
            onTap: () => viewModel.update(
              settings.copyWith(readAloud: !settings.readAloud),
            ),
          ),
          ListRow(
            leadingIcon: UsaydIcons.sparkles,
            title: l10n.kidsSounds,
            subtitle: l10n.kidsSoundsSub,
            toggled: settings.celebrationSounds,
            trailing: chip(settings.celebrationSounds),
            showDivider: false,
            onTap: () => viewModel.update(
              settings.copyWith(celebrationSounds: !settings.celebrationSounds),
            ),
          ),
        ],
      ),
    );
  }
}

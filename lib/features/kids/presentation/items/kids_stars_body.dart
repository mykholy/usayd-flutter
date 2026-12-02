part of '../kids_stars_screen.dart';

/// Badge grid (earned / “Not yet earned”), privacy note, Earn a star today.
class _KidsStarsBody extends StatelessWidget {
  const _KidsStarsBody({required this.view});

  final KidsStarsView view;

  static String _art(String key, bool earned) {
    final base = switch (key) {
      'sunrise' => UsaydAssets.kidsBadgeSunrise,
      'flame' => UsaydAssets.kidsBadgeFlame,
      'bookOpen' => UsaydAssets.kidsBadgeBookOpen,
      'mic' => UsaydAssets.kidsBadgeMic,
      'moonStar' => UsaydAssets.kidsBadgeMoonStar,
      _ => UsaydAssets.kidsBadgeCrown,
    };
    return earned ? base : base.replaceFirst('.svg', '-locked.svg');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final badges = view.badges;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        Semantics(
          label: l10n.kidsBadgesLabel,
          container: true,
          explicitChildNodes: true,
          child: Column(
            spacing: UsaydSpace.s12,
            children: [
              for (var i = 0; i < badges.length; i += 2)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: UsaydSpace.s12,
                    children: [
                      for (final b in badges.skip(i).take(2))
                        Expanded(
                          child: BadgeTile(
                            asset: _art(b.artKey, b.earned),
                            title: context.loc(b.title),
                            caption: b.earned
                                ? context.loc(b.caption)
                                : l10n.kidsBadgeLocked,
                            earned: b.earned,
                          ),
                        ),
                      if (i + 1 >= badges.length)
                        const Expanded(child: SizedBox.shrink()),
                    ],
                  ),
                ),
            ],
          ),
        ),
        InlineAlert(title: l10n.kidsPrivateTitle, body: l10n.kidsPrivateBody),
        UsaydButton(
          label: l10n.kidsEarnStar,
          variant: UsaydButtonVariant.accent,
          size: UsaydButtonSize.lg,
          expand: true,
          onPressed: () => context.go(AppRoute.kidsToday),
        ),
      ],
    );
  }
}

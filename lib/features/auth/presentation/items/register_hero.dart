part of '../register_screen.dart';

/// “Create learner account” + underline ornament + subtitle + the
/// hand-drawn wird map on paper (night scene on night).
class _RegisterHero extends StatelessWidget {
  const _RegisterHero();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: UsaydSpace.s8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s8,
            children: [
              Semantics(
                header: true,
                child: Text(
                  context.l10n.registerTitle,
                  style: context.type.h2.copyWith(color: context.surfaceTx),
                ),
              ),
              const AuthOrnament(width: 112),
              Text(
                context.l10n.registerSubtitle,
                style: context.type.bodyS.copyWith(color: context.surfaceTx2),
              ),
            ],
          ),
        ),
        UsaydIllustration(
          context.onNight
              ? UsaydAssets.heroNightScene
              : UsaydAssets.onboardingWird,
          width: 120,
          height: context.onNight ? 110 : 100,
        ),
      ],
    );
  }
}

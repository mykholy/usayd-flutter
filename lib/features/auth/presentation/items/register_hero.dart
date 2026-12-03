part of '../register_screen.dart';

/// “Create learner account” (Naskh display) + Mushaf star ornament +
/// subtitle + night scene.
class _RegisterHero extends StatelessWidget {
  const _RegisterHero();

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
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
                  style: context.type.h2.copyWith(color: c.txOnBrand),
                ),
              ),
              const AuthOrnament(width: 112),
              Text(
                context.l10n.registerSubtitle,
                style: context.type.bodyS.copyWith(color: c.txOnBrand2),
              ),
            ],
          ),
        ),
        const UsaydIllustration(
          UsaydAssets.heroNightScene,
          width: 110,
          height: 110,
        ),
      ],
    );
  }
}

part of '../login_screen.dart';

/// “Memorize Quran with a teacher who knows you” + underline ornament + the
/// hand-drawn teacher on paper (night scene on night).
class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: UsaydSpace.s8,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Text(
          context.l10n.loginHero,
          style: context.type.h2.copyWith(color: context.surfaceTx),
        ),
      ),
      const AuthOrnament(),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: UsaydIllustration(
          context.onNight
              ? UsaydAssets.heroNightScene
              : UsaydAssets.onboardingTeacher,
          width: 180,
          height: 150,
        ),
      ),
    ],
  );
}

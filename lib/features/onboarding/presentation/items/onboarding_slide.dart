part of '../onboarding_screen.dart';

/// One welcome page's content.
class _OnboardingSlide {
  const _OnboardingSlide({
    required this.art,
    required this.kicker,
    required this.title,
    required this.body,
    required this.tint,
  });

  final String art;
  final String kicker;
  final String title;
  final String body;

  /// Pastel behind the illustration (a status background token).
  final Color tint;

  static List<_OnboardingSlide> all(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    return [
      _OnboardingSlide(
        art: UsaydAssets.onboardingTeacher,
        kicker: l10n.onboarding1Kicker,
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
        tint: c.warnBg,
      ),
      _OnboardingSlide(
        art: UsaydAssets.onboardingWird,
        kicker: l10n.onboarding2Kicker,
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
        tint: c.okBg,
      ),
      _OnboardingSlide(
        art: UsaydAssets.onboardingProgress,
        kicker: l10n.onboarding3Kicker,
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
        tint: c.infoBg,
      ),
    ];
  }
}

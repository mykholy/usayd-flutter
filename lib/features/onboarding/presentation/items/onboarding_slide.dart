part of '../onboarding_screen.dart';

/// One welcome page's content.
class _OnboardingSlide {
  const _OnboardingSlide({
    required this.art,
    required this.kicker,
    required this.title,
    required this.body,
  });

  final String art;
  final String kicker;
  final String title;
  final String body;

  static List<_OnboardingSlide> all(BuildContext context) {
    final l10n = context.l10n;
    return [
      _OnboardingSlide(
        art: UsaydAssets.onboardingTeacher,
        kicker: l10n.onboarding1Kicker,
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      _OnboardingSlide(
        art: UsaydAssets.onboardingWird,
        kicker: l10n.onboarding2Kicker,
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      _OnboardingSlide(
        art: UsaydAssets.onboardingProgress,
        kicker: l10n.onboarding3Kicker,
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
      ),
    ];
  }
}

/// Illustration on top, then a handwritten kicker, a bold heading and the
/// body, start-aligned. Scrolls when large text needs the room.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s16),
                child: UsaydIllustration(
                  slide.art,
                  themed: true,
                  height: (box.maxHeight * 0.56).clamp(180, 380).toDouble(),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: box.maxHeight * 0.07),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.kicker,
                      style: context.type.hand.copyWith(
                        color: c.txAccent,
                        fontSize: 24,
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        slide.title,
                        style: context.type.h1.copyWith(height: 1.35),
                      ),
                    ),
                    const SizedBox(height: UsaydSpace.s10),
                    Text(
                      slide.body,
                      style: context.type.bodyL.copyWith(color: c.tx2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

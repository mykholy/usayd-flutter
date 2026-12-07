part of '../onboarding_screen.dart';

/// Brand mark + name at the start, “Skip” at the end (hidden on the last
/// page, where Start does the same).
class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar({required this.onSkip});

  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final skip = onSkip;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        UsaydSpace.s24,
        UsaydSpace.s12,
        UsaydSpace.s12,
        UsaydSpace.s4,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: UsaydSize.platformTouchMin,
        ),
        child: Row(
          spacing: UsaydSpace.s8,
          children: [
            BrandMark(onNight: c.isDark),
            Expanded(
              child: Text(
                context.l10n.appName,
                style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            if (skip != null)
              UsaydButton(
                label: context.l10n.onboardingSkip,
                variant: UsaydButtonVariant.ghost,
                onPressed: skip,
              ),
          ],
        ),
      ),
    );
  }
}

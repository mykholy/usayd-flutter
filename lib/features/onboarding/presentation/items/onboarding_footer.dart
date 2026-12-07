part of '../onboarding_screen.dart';

/// Page dots at the start, the ink “Next →” (or “Start →”) pill at the end.
class _OnboardingFooter extends StatelessWidget {
  const _OnboardingFooter({
    required this.index,
    required this.count,
    required this.last,
    required this.onNext,
  });

  final int index;
  final int count;
  final bool last;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final motion = context.motion;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        UsaydSpace.s24,
        UsaydSpace.s8,
        UsaydSpace.s24,
        UsaydSpace.s20,
      ),
      child: Row(
        children: [
          Semantics(
            label: l10n.onboardingPage(fmt.count(index + 1), fmt.count(count)),
            excludeSemantics: true,
            child: Row(
              spacing: UsaydSpace.s6,
              children: [
                for (var i = 0; i < count; i++)
                  AnimatedContainer(
                    duration: motion.base,
                    width: i == index ? 28 : 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: i == index
                          ? c.act
                          : c.isDark
                          ? c.lineStrong
                          : c.bgSunken,
                      borderRadius: BorderRadius.circular(UsaydRadius.full),
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 150),
            child: UsaydButton(
              label: last ? l10n.onboardingStart : l10n.onboardingNext,
              trailingIcon: UsaydIcons.arrowRight,
              onPressed: onNext,
            ),
          ),
        ],
      ),
    );
  }
}

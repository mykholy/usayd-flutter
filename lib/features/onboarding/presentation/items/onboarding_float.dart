part of '../onboarding_screen.dart';

/// Idle bob for the illustration: a slow 8px rise and fall. Still when
/// reduced motion is on.
class _OnboardingFloat extends StatefulWidget {
  const _OnboardingFloat({required this.child, required this.phase});

  final Widget child;
  final int phase;

  @override
  State<_OnboardingFloat> createState() => _OnboardingFloatState();
}

class _OnboardingFloatState extends State<_OnboardingFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
    value: widget.phase * 0.33 % 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.enabled) {
      if (!_bob.isAnimating) unawaited(_bob.repeat(reverse: true));
    } else {
      _bob.stop();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _bob,
    child: widget.child,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, (Curves.easeInOut.transform(_bob.value) - 0.5) * 8),
      child: child,
    ),
  );
}

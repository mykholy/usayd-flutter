import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_motion.dart';

/// Cross-fades a loading skeleton into the content (USYD-759).
///
/// While [loading] flips, the skeleton fades and settles away as the
/// content fades in over it, in the same constraints, so nothing jumps.
/// Changes that keep [loading] the same (data to error, a refresh) swap in
/// place. Instant with reduced motion.
class SkeletonReveal extends StatelessWidget {
  const SkeletonReveal({super.key, required this.loading, required this.child});

  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.motion.enabled) return child;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 220),
      switchInCurve: UsaydMotion.ease,
      switchOutCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.passthrough,
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) => Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - animation.value)),
            child: child,
          ),
        ),
      ),
      child: KeyedSubtree(key: ValueKey(loading), child: child),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_motion.dart';
import '../../tokens/usayd_spacing.dart';

/// Labelled progress bar (`.u-bar`). The fill grows from the reading-start
/// side over 1.3 s (instant with reduced motion). [value] is 0…1.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    required this.label,
    this.ok = false,
    this.onNight = false,
  });

  final double value;
  final String label;

  /// Success fill (`.u-bar.ok`) instead of lamp.
  final bool ok;
  final bool onNight;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final clamped = value.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();
    final motion = context.motion;
    return Semantics(
      label: label,
      value: '$percent%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(UsaydRadius.full),
        child: Container(
          height: UsaydSize.progressHeight,
          color: onNight ? c.txOnBrand.withValues(alpha: 0.16) : c.bgSunken,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: motion.enabled ? 0 : clamped, end: clamped),
            duration: motion.progressFill,
            curve: UsaydMotion.ease,
            builder: (context, v, _) => FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: v,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ok ? c.ok : c.lamp,
                  borderRadius: BorderRadius.circular(UsaydRadius.full),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

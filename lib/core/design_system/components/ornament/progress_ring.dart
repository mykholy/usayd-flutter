import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_motion.dart';
import 'ornament_geometry.dart';

part 'items/progress_ring_painter.dart';

/// Wird progress ring (`.v2-ring`): track, lamp arc with an eight-point
/// star at its tip and eight ornament ticks. [label] is the full spoken
/// value (e.g. “40% of today’s wird done”); [child] is the visual centre.
/// The ring never mirrors in RTL (it reads like a clock).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.label,
    this.child,
    this.size = 76,
    this.strokeWidth = 7,
    this.trackColor,
    this.valueColor,
  });

  /// 0…1.
  final double value;
  final String label;
  final Widget? child;
  final double size;
  final double strokeWidth;

  /// Defaults suit a night header: glass track, lamp arc.
  final Color? trackColor;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final track = trackColor ?? c.txOnBrand.withValues(alpha: 0.14);
    final arc = valueColor ?? c.lamp;
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: target),
          duration: context.motion.progressFill,
          curve: UsaydMotion.ease,
          child: child == null ? null : Center(child: child),
          builder: (context, v, centre) => CustomPaint(
            painter: _ProgressRingPainter(
              value: v,
              track: track,
              arc: arc,
              strokeWidth: strokeWidth,
            ),
            child: centre,
          ),
        ),
      ),
    );
  }
}

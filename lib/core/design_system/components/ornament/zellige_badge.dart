import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../tokens/usayd_spacing.dart';
import 'ornament_geometry.dart';

part 'items/zellige_painter.dart';

/// Zellige tile (`.z-art`): a tinted square with an eight-point rosette,
/// corner stars and a cleared octagon carrying the [icon]. Decorative —
/// the adjacent label carries the meaning.
class ZelligeBadge extends StatelessWidget {
  const ZelligeBadge({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 56,
    this.radius = UsaydRadius.md,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          painter: _ZelligePainter(background: background, ink: foreground),
          child: Center(
            child: Icon(icon, size: size * 0.4, color: foreground),
          ),
        ),
      ),
    ),
  );
}

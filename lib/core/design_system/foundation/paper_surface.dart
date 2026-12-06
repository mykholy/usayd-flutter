import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/token_context.dart';
import 'surface_tone.dart';
import 'usayd_icons.dart';

part 'items/doodle_pattern_painter.dart';

/// Paper surface: warm page colour with a faint hand-drawn doodle wallpaper
/// (books, pencils, stars, moons…) and a soft yellow glow at the top-end
/// corner. Used by the light header. Kids gets a mint wash and bigger,
/// multi-colour doodles.
class PaperSurface extends StatelessWidget {
  const PaperSurface({super.key, required this.child, this.borderRadius});

  final Widget child;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final glowX = 0.85 * (context.isRtl ? -1 : 1);
    final kids = context.mode.isKids;
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgPage,
          gradient: kids
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.okBg, c.bgPage],
                  stops: const [0, 0.9],
                )
              : RadialGradient(
                  center: Alignment(glowX, -0.9),
                  radius: 1.2,
                  colors: [
                    c.lamp.withValues(alpha: 0.16),
                    c.bgPage.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.7],
                ),
        ),
        child: CustomPaint(
          painter: DoodlePatternPainter(
            color: c.tx.withValues(alpha: 0.055),
            textDirection: Directionality.of(context),
            playful: kids,
            palette: [
              for (final tone in [c.lamp, c.ok, c.info, c.clay])
                tone.withValues(alpha: 0.34),
            ],
          ),
          child: SurfaceTone(night: false, child: child),
        ),
      ),
    );
  }
}

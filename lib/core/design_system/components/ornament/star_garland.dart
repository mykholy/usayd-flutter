import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import 'ornament_geometry.dart';

part 'items/star_garland_painter.dart';

/// Kids festive garland: a sagging thread with hanging stars, crescents and
/// lanterns in the kids accent palette. Decorative, faceless, static (no
/// motion to disable).
class StarGarland extends StatelessWidget {
  const StarGarland({super.key, this.height = 44, this.count = 7});

  final double height;

  /// Number of hanging ornaments.
  final int count;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _StarGarlandPainter(
          thread: context.tokens.txOnBrand.withValues(alpha: 0.35),
          count: count,
        ),
      ),
    ),
  );
}

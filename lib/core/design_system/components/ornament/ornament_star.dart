import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import 'ornament_geometry.dart';

/// A single painted eight-point star (section marks, dividers).
/// Decorative; defaults to lamp on night, brass on parchment.
class OrnamentStar extends StatelessWidget {
  const OrnamentStar({super.key, this.size = 12, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _OrnamentStarPainter(color ?? (c.isDark ? c.lamp : c.brass)),
      ),
    );
  }
}

class _OrnamentStarPainter extends CustomPainter {
  const _OrnamentStarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawPath(OrnamentGeometry.star8(c, r), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_OrnamentStarPainter old) => old.color != color;
}

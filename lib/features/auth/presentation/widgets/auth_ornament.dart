import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

/// Decorative divider for the auth flow: hairline · eight-point star
/// (the Rub el Hizb motif that marks sections in the printed Mushaf) ·
/// hairline. Purely geometric (no text, no figures) and excluded from
/// semantics. Defaults to lamp gold, which is meant for the night header;
/// pass `brass` on parchment (lamp is never used as ink on parchment).
class AuthOrnament extends StatelessWidget {
  const AuthOrnament({super.key, this.color, this.width = 132});

  final Color? color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final tint =
        color ??
        (context.onNight ? context.tokens.lamp : context.tokens.txAccent);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: 22,
        child: CustomPaint(painter: _OrnamentPainter(tint)),
      ),
    );
  }
}

class _OrnamentPainter extends CustomPainter {
  _OrnamentPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.height / 2 - 1;
    final gap = r + 6;

    // Hairlines fade outward so the star reads as the centre of gravity.
    for (final dir in [-1.0, 1.0]) {
      final from = Offset(c.dx + dir * gap, c.dy);
      final to = Offset(dir < 0 ? 0 : size.width, c.dy);
      final line = Paint()
        ..strokeWidth = 1
        ..shader = LinearGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromPoints(from, to));
      canvas.drawLine(from, to, line);
    }

    // Solid eight-point star: two squares 45° apart whose corners touch r.
    // Filled, because a thin outline at this size reads as a cog.
    final side = r * math.sqrt2;
    final square = Path()
      ..addRect(
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
      );
    final fill = Paint()..color = color;
    for (final turn in [0.0, math.pi / 4]) {
      canvas.drawPath(
        square.transform(
          (Matrix4.translationValues(c.dx, c.dy, 0)..rotateZ(turn)).storage,
        ),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_OrnamentPainter old) => old.color != color;
}

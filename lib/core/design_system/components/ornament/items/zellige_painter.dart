part of '../zellige_badge.dart';

/// Rosette of two offset stars, eight rays, corner stars and a cleared
/// central octagon. Strokes use the tile [ink] at low alpha so the icon
/// stays the strongest mark.
class _ZelligePainter extends CustomPainter {
  const _ZelligePainter({required this.background, required this.ink});

  final Color background;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, s / 64)
      ..strokeJoin = StrokeJoin.round;

    // Rays from the centre to the edges, under everything else.
    line.color = ink.withValues(alpha: 0.12);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * s, line);
    }

    // Two interlaced rosettes.
    canvas.drawPath(
      OrnamentGeometry.star8(c, s * 0.56),
      line..color = ink.withValues(alpha: 0.24),
    );
    canvas.drawPath(
      OrnamentGeometry.star8(c, s * 0.46, rotation: math.pi / 8),
      line..color = ink.withValues(alpha: 0.16),
    );

    // Quarter stars in the corners.
    final corner = Paint()..color = ink.withValues(alpha: 0.16);
    for (final p in [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ]) {
      canvas.drawPath(OrnamentGeometry.star8(p, s * 0.2), corner);
    }

    // Cleared octagon behind the icon.
    final oct = OrnamentGeometry.octagon(c, s * 0.3);
    canvas.drawPath(oct, Paint()..color = background);
    canvas.drawPath(oct, line..color = ink.withValues(alpha: 0.3));
  }

  @override
  bool shouldRepaint(_ZelligePainter old) =>
      old.background != background || old.ink != ink;
}

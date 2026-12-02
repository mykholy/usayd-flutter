part of '../night_surface.dart';

/// 8-point star lattice from `--pat-night` (56 px tile, lamp at 8.5 %).
class _StarPatternPainter extends CustomPainter {
  const _StarPatternPainter({required this.color, required this.tile});

  final Color color;
  final double tile;

  Path _tilePath() {
    final k = tile / 56;
    final p = Path()
      ..addRect(Rect.fromLTRB(16.91 * k, 16.91 * k, 39.09 * k, 39.09 * k))
      ..moveTo(28 * k, 12.32 * k)
      ..lineTo(43.68 * k, 28 * k)
      ..lineTo(28 * k, 43.68 * k)
      ..lineTo(12.32 * k, 28 * k)
      ..close();
    void seg(double x1, double y1, double x2, double y2) => p
      ..moveTo(x1 * k, y1 * k)
      ..lineTo(x2 * k, y2 * k);
    seg(28, 0, 28, 12.32);
    seg(28, 56, 28, 43.68);
    seg(0, 28, 12.32, 28);
    seg(56, 28, 43.68, 28);
    seg(0, 0, 16.91, 16.91);
    seg(56, 0, 39.09, 16.91);
    seg(0, 56, 16.91, 39.09);
    seg(56, 56, 39.09, 39.09);
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = _tilePath();
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var y = 0.0; y < size.height; y += tile) {
      for (var x = 0.0; x < size.width; x += tile) {
        canvas.drawPath(path.shift(Offset(x, y)), paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPatternPainter old) =>
      old.color != color || old.tile != tile;
}

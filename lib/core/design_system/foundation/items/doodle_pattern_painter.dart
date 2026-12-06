part of '../paper_surface.dart';

/// Faint line-icon wallpaper: a 132 px tile of learning doodles at fixed,
/// slightly tilted positions, repeated over the surface. Deterministic, so
/// screenshots and goldens stay stable.
class DoodlePatternPainter extends CustomPainter {
  DoodlePatternPainter({required this.color, required this.textDirection});

  final Color color;
  final TextDirection textDirection;

  static const double tile = 132;

  // (glyph, x, y, size, turn in degrees) inside one tile.
  static const _doodles = <(IconData, double, double, double, double)>[
    (UsaydIcons.bookOpen, 10, 12, 26, -10),
    (UsaydIcons.star, 78, 6, 16, 12),
    (UsaydIcons.pencil, 100, 40, 24, 20),
    (UsaydIcons.moonStar, 44, 52, 22, -6),
    (UsaydIcons.lightbulb, 8, 86, 22, 8),
    (UsaydIcons.sparkles, 74, 92, 18, -14),
    (UsaydIcons.bookmark, 112, 104, 16, 10),
    (UsaydIcons.graduationCap, 40, 108, 22, -4),
  ];

  final _cache = <IconData, TextPainter>{};

  TextPainter _glyph(IconData icon, double size) =>
      _cache.putIfAbsent(icon, () {
        return TextPainter(
          textDirection: textDirection,
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              fontSize: size,
              height: 1,
              color: color,
            ),
          ),
        )..layout();
      });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var ty = 0.0; ty < size.height; ty += tile) {
      // Every other row shifts half a tile so the grid never reads as one.
      final shift = ((ty / tile).round().isOdd) ? tile / 2 : 0.0;
      for (var tx = -shift; tx < size.width; tx += tile) {
        for (final (icon, x, y, s, turn) in _doodles) {
          final glyph = _glyph(icon, s);
          canvas
            ..save()
            ..translate(tx + x + s / 2, ty + y + s / 2)
            ..rotate(turn * math.pi / 180);
          glyph.paint(canvas, Offset(-glyph.width / 2, -glyph.height / 2));
          canvas.restore();
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(DoodlePatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.textDirection != textDirection;
}

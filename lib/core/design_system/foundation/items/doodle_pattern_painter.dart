part of '../paper_surface.dart';

/// Faint line-icon wallpaper: a tile of doodles at fixed, slightly tilted
/// positions, repeated over the surface. Deterministic, so screenshots and
/// goldens stay stable.
///
/// [playful] (Kids) uses bigger, friendlier doodles in several soft colours
/// instead of one ink tint.
class DoodlePatternPainter extends CustomPainter {
  DoodlePatternPainter({
    required this.color,
    required this.textDirection,
    this.playful = false,
    this.palette = const [],
  });

  /// The single tint of the Pro wallpaper.
  final Color color;
  final TextDirection textDirection;
  final bool playful;

  /// Kids: doodle colours, used in turn.
  final List<Color> palette;

  static const double tile = 132;
  static const double playfulTile = 156;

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

  static const _playfulDoodles = <(IconData, double, double, double, double)>[
    (UsaydIcons.star, 12, 10, 34, -12),
    (UsaydIcons.cloud, 92, 8, 40, 0),
    (UsaydIcons.moonStar, 58, 58, 32, 10),
    (UsaydIcons.heart, 122, 66, 26, 14),
    (UsaydIcons.sparkles, 10, 96, 30, -8),
    (UsaydIcons.bookOpen, 84, 112, 32, -6),
    (UsaydIcons.sun, 40, 128, 24, 8),
  ];

  final _cache = <int, TextPainter>{};

  TextPainter _glyph(int key, IconData icon, double size, Color tint) =>
      _cache.putIfAbsent(key, () {
        return TextPainter(
          textDirection: textDirection,
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              fontSize: size,
              height: 1,
              color: tint,
            ),
          ),
        )..layout();
      });

  @override
  void paint(Canvas canvas, Size size) {
    final cell = playful ? playfulTile : tile;
    final doodles = playful ? _playfulDoodles : _doodles;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var ty = 0.0; ty < size.height; ty += cell) {
      // Every other row shifts half a tile so the grid never reads as one.
      final shift = ((ty / cell).round().isOdd) ? cell / 2 : 0.0;
      for (var tx = -shift; tx < size.width; tx += cell) {
        for (var i = 0; i < doodles.length; i++) {
          final (icon, x, y, s, turn) = doodles[i];
          final tint = playful && palette.isNotEmpty
              ? palette[i % palette.length]
              : color;
          final glyph = _glyph(i, icon, s, tint);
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
  bool shouldRepaint(DoodlePatternPainter old) =>
      old.color != color ||
      old.textDirection != textDirection ||
      old.playful != playful ||
      old.palette.length != palette.length ||
      !_samePalette(old.palette);

  bool _samePalette(List<Color> other) {
    for (var i = 0; i < palette.length; i++) {
      if (palette[i] != other[i]) return false;
    }
    return true;
  }
}

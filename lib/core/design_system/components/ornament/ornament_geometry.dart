import 'dart:math' as math;
import 'dart:ui';

/// Mushaf-ornament geometry shared by the ornament painters: the
/// eight-point star (khatam), the octagon and the pointed mihrab arch.
abstract final class OrnamentGeometry {
  /// Inner/outer radius ratio of a {8/2} star — two overlapping squares.
  static const double _starInner = 0.765;

  /// Eight-point star centred on [c] with outer radius [r].
  static Path star8(Offset c, double r, {double rotation = 0}) {
    final p = Path();
    for (var i = 0; i < 16; i++) {
      final a = rotation - math.pi / 2 + i * math.pi / 8;
      final rr = i.isEven ? r : r * _starInner;
      final x = c.dx + rr * math.cos(a);
      final y = c.dy + rr * math.sin(a);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    return p..close();
  }

  /// Regular octagon centred on [c] with circumradius [r] (flat top).
  static Path octagon(Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final a = math.pi / 8 + i * math.pi / 4;
      final x = c.dx + r * math.cos(a);
      final y = c.dy + r * math.sin(a);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    return p..close();
  }

  /// Pointed (mihrab) arch filling [rect]; [spring] is the springline as a
  /// fraction of the height, measured from the top.
  static Path arch(Rect rect, {double spring = 0.42}) {
    final w = rect.width;
    final h = rect.height;
    final l = rect.left;
    final t = rect.top;
    final sy = t + h * spring;
    return Path()
      ..moveTo(l, rect.bottom)
      ..lineTo(l, sy)
      ..cubicTo(
        l,
        t + h * spring * 0.38,
        l + w * 0.30,
        t + h * 0.05,
        l + w / 2,
        t,
      )
      ..cubicTo(
        l + w * 0.70,
        t + h * 0.05,
        rect.right,
        t + h * spring * 0.38,
        rect.right,
        sy,
      )
      ..lineTo(rect.right, rect.bottom)
      ..close();
  }

  /// Crescent: a disc of radius [r] minus an offset disc (decorative only).
  static Path crescent(Offset c, double r) {
    final outer = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: c.translate(r * 0.45, -r * 0.2),
          radius: r * 0.85,
        ),
      );
    return Path.combine(PathOperation.difference, outer, cut);
  }
}

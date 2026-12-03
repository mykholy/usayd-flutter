part of '../kids_path.dart';

/// Road geometry for one row, in start-relative fractions of the rail.
/// `null` ends the road at the node (first / last stop).
class _RoadSpec {
  const _RoadSpec({
    required this.xTop,
    required this.xNode,
    required this.xBottom,
    required this.topDone,
    required this.bottomDone,
  });

  final double? xTop;
  final double xNode;
  final double? xBottom;

  /// The half above / below the node has been travelled.
  final bool topDone;
  final bool bottomDone;
}

/// Paints this row's piece of the winding road: an edged track, a solid
/// green line where the learner has reached, a dashed guide ahead. Curves
/// leave and enter vertically, so pieces join smoothly across rows.
class _RoadPainter extends CustomPainter {
  const _RoadPainter({
    required this.spec,
    required this.rtl,
    required this.edge,
    required this.surface,
    required this.done,
    required this.ahead,
  });

  final _RoadSpec spec;
  final bool rtl;
  final Color edge;
  final Color surface;
  final Color done;
  final Color ahead;

  double _px(double f, double w) => (rtl ? 1 - f : f) * w;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cy = h / 2;
    final xn = _px(spec.xNode, w);
    final top = spec.xTop;
    final bottom = spec.xBottom;
    if (top != null) {
      final x0 = _px(top, w);
      final p = Path()
        ..moveTo(x0, 0)
        ..cubicTo(x0, cy * 0.55, xn, cy * 0.45, xn, cy);
      _segment(canvas, p, spec.topDone);
    }
    if (bottom != null) {
      final x1 = _px(bottom, w);
      final p = Path()
        ..moveTo(xn, cy)
        ..cubicTo(xn, cy + cy * 0.55, x1, cy + cy * 0.45, x1, h);
      _segment(canvas, p, spec.bottomDone);
    }
  }

  void _segment(Canvas canvas, Path path, bool travelled) {
    Paint stroke(Color c, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.butt
      ..color = c;
    canvas
      ..drawPath(path, stroke(edge, 16))
      ..drawPath(path, stroke(surface, 12));
    if (travelled) {
      canvas.drawPath(path, stroke(done, 5));
      return;
    }
    final dash = stroke(ahead, 2.5)..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      for (var d = 2.0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 5), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) =>
      old.spec != spec ||
      old.rtl != rtl ||
      old.edge != edge ||
      old.surface != surface ||
      old.done != done ||
      old.ahead != ahead;
}

part of '../progress_ring.dart';

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.value,
    required this.track,
    required this.arc,
    required this.strokeWidth,
  });

  final double value;
  final Color track;
  final Color arc;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = (size.shortestSide - strokeWidth) / 2 - 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = track;
    canvas.drawCircle(c, r, ring);

    // Eight ornament ticks just inside the track.
    final tick = Paint()..color = track;
    final tr = r - strokeWidth / 2 - 4;
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + i * math.pi / 4;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * tr, 1.2, tick);
    }

    if (value <= 0) return;
    final sweep = 2 * math.pi * value;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      sweep,
      false,
      ring
        ..color = arc
        ..strokeCap = StrokeCap.round,
    );
    final end = -math.pi / 2 + sweep;
    final tip = c + Offset(math.cos(end), math.sin(end)) * r;
    canvas.drawPath(
      OrnamentGeometry.star8(tip, strokeWidth * 0.95, rotation: end),
      Paint()..color = arc,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter old) =>
      old.value != value ||
      old.track != track ||
      old.arc != arc ||
      old.strokeWidth != strokeWidth;
}

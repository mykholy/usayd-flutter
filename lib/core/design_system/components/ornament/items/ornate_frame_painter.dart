part of '../ornate_frame.dart';

class _OrnateFramePainter extends CustomPainter {
  const _OrnateFramePainter({
    required this.color,
    required this.background,
    required this.radius,
    required this.gap,
  });

  final Color color;
  final Color background;
  final double radius;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = (Offset.zero & size).deflate(0.75);
    final r = math.min(radius, outer.shortestSide / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = 1.5;
    canvas.drawRRect(RRect.fromRectAndRadius(outer, Radius.circular(r)), line);
    final inner = outer.deflate(gap / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(inner, Radius.circular(math.max(0, r - gap / 2))),
      line
        ..strokeWidth = 0.8
        ..color = color.withValues(alpha: 0.45),
    );

    // Stars on the 45° point of each corner arc.
    final fill = Paint()..color = color;
    final k = r * (1 - math.cos(math.pi / 4));
    for (final p in [
      Offset(outer.left + k, outer.top + k),
      Offset(outer.right - k, outer.top + k),
      Offset(outer.left + k, outer.bottom - k),
      Offset(outer.right - k, outer.bottom - k),
    ]) {
      canvas.drawPath(OrnamentGeometry.star8(p, 4.5), fill);
    }

    // Cartouche: break the top rule and set a larger star in the gap.
    final top = Offset(outer.center.dx, outer.top);
    canvas.drawRect(
      Rect.fromCenter(center: top, width: 26, height: 6),
      Paint()..color = background,
    );
    canvas.drawPath(OrnamentGeometry.star8(top, 6.5), fill);
    canvas.drawCircle(top, 2, Paint()..color = background);
  }

  @override
  bool shouldRepaint(_OrnateFramePainter old) =>
      old.color != color ||
      old.background != background ||
      old.radius != radius ||
      old.gap != gap;
}

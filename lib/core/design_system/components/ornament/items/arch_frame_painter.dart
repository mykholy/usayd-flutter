part of '../arch_frame.dart';

class _ArchClipper extends CustomClipper<Path> {
  const _ArchClipper();

  @override
  Path getClip(Size size) => OrnamentGeometry.arch(Offset.zero & size);

  @override
  bool shouldReclip(_ArchClipper oldClipper) => false;
}

/// Outer arch (1.5), inner hairline arch, keystone star and plinth.
class _ArchFramePainter extends CustomPainter {
  const _ArchFramePainter({required this.color, required this.pad});

  final Color color;
  final double pad;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(
      pad,
      pad,
      size.width - pad,
      size.height - pad / 2,
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(OrnamentGeometry.arch(rect), stroke);
    canvas.drawPath(
      OrnamentGeometry.arch(rect.deflate(3.5)),
      stroke
        ..strokeWidth = 0.8
        ..color = color.withValues(alpha: 0.55),
    );
    // Plinth: a slightly wider base line.
    canvas.drawLine(
      Offset(rect.left - 3, rect.bottom),
      Offset(rect.right + 3, rect.bottom),
      Paint()
        ..color = color
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    // Keystone at the apex.
    canvas.drawPath(
      OrnamentGeometry.star8(Offset(size.width / 2, rect.top), pad - 0.5),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ArchFramePainter old) =>
      old.color != color || old.pad != pad;
}

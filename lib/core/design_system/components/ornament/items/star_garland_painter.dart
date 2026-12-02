part of '../star_garland.dart';

class _StarGarlandPainter extends CustomPainter {
  const _StarGarlandPainter({required this.thread, required this.count});

  final Color thread;
  final int count;

  static const _colors = [
    UsaydPalette.kidsGold,
    UsaydPalette.kidsMint,
    UsaydPalette.kidsSky,
    UsaydPalette.kidsCoral,
  ];
  static const _drops = [8.0, 15.0, 11.0, 17.0, 9.0, 14.0, 12.0];

  Offset _quad(Offset a, Offset ctl, Offset b, double t) {
    final u = 1 - t;
    return a * (u * u) + ctl * (2 * u * t) + b * (t * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const a = Offset(0, 3);
    final b = Offset(size.width, 3);
    final ctl = Offset(size.width / 2, size.height * 0.5);
    final string = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = thread;
    canvas.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(ctl.dx, ctl.dy, b.dx, b.dy),
      string,
    );

    for (var i = 0; i < count; i++) {
      final p = _quad(a, ctl, b, (i + 1) / (count + 1));
      final drop = _drops[i % _drops.length];
      final end = p.translate(0, drop);
      canvas.drawLine(p, end, string..strokeWidth = 0.9);
      final fill = Paint()..color = _colors[i % _colors.length];
      switch (i % 3) {
        case 0:
          canvas.drawPath(
            OrnamentGeometry.star8(end.translate(0, 6), 6.5),
            fill,
          );
        case 1:
          canvas.drawPath(
            OrnamentGeometry.crescent(end.translate(0, 6), 6),
            fill,
          );
        default:
          // Small lantern: cap, body, finial.
          canvas
            ..drawRect(
              Rect.fromCenter(
                center: end.translate(0, 1.5),
                width: 5,
                height: 3,
              ),
              fill,
            )
            ..drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: end.translate(0, 8),
                  width: 8,
                  height: 10,
                ),
                const Radius.circular(2.5),
              ),
              fill,
            )
            ..drawCircle(end.translate(0, 14.5), 1.3, fill);
      }
    }
  }

  @override
  bool shouldRepaint(_StarGarlandPainter old) =>
      old.thread != thread || old.count != count;
}

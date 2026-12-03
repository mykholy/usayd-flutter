part of '../splash_screen.dart';

/// The Usayd mark (canopy, three lamps, open mushaf) drawn from the SVG
/// geometry so its parts can animate. [t] is 0…1 over the 1.3 s intro.
class _SplashMarkPainter extends CustomPainter {
  const _SplashMarkPainter(this.t);

  final double t;

  static double _seg(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64);
    canvas.translate(0, 1.5);
    const lamp = UsaydPalette.nightLamp;
    final arc = _seg(t, 0, 0.77);
    final stroke = Paint()
      ..color = lamp
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(32, 31), radius: 18),
      math.pi,
      math.pi * arc,
      false,
      stroke,
    );
    final lamps = [
      (32.0, 26.0, 3.2, 16.0, 0.615),
      (24.2, 27.0, 2.4, 18.2, 0.73),
      (39.8, 27.0, 2.4, 18.2, 0.846),
    ];
    for (final (x, y, r, top, start) in lamps) {
      final on = _seg(t, start, start + 0.12);
      if (on == 0) continue;
      final chain = Paint()
        ..color = lamp.withValues(alpha: on)
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x, top), Offset(x, y - r), chain);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = lamp.withValues(alpha: on),
      );
    }
    final book = _seg(t, 0.23, 0.85);
    canvas.translate(0, 6 * (1 - book));
    final page = Paint()
      ..color = UsaydPalette.nightText.withValues(alpha: book);
    canvas.drawPath(
      Path()
        ..moveTo(30.6, 51)
        ..lineTo(30.6, 41.4)
        ..cubicTo(25, 38.4, 18, 38, 12, 40)
        ..lineTo(12, 48.6)
        ..cubicTo(18, 46.6, 25, 47.4, 30.6, 51)
        ..close(),
      page,
    );
    canvas.drawPath(
      Path()
        ..moveTo(33.4, 51)
        ..lineTo(33.4, 41.4)
        ..cubicTo(39, 38.4, 46, 38, 52, 40)
        ..lineTo(52, 48.6)
        ..cubicTo(46, 46.6, 39, 47.4, 33.4, 51)
        ..close(),
      page,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SplashMarkPainter old) => old.t != t;
}

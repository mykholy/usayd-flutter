part of '../kids_path.dart';

/// Stop on the road: mastered (green check in a soft ring), current (lamp
/// star over a painted star halo), upcoming (raised disc with a lock).
class _PathNode extends StatelessWidget {
  const _PathNode({required this.state});

  final KidsStationState state;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return switch (state) {
      KidsStationState.mastered => _disc(
        size: 54,
        fill: c.ok,
        ring: c.okBg,
        child: const Icon(
          UsaydIcons.check,
          color: UsaydPalette.onOk,
          size: UsaydSize.iconL,
        ),
      ),
      KidsStationState.current => SizedBox.square(
        dimension: 88,
        child: CustomPaint(
          painter: _HaloPainter(c.lamp),
          child: Center(
            child: _disc(
              size: 62,
              fill: c.lamp,
              ring: c.bgRaised,
              shadow: c.lamp.withValues(alpha: 0.55),
              child: Icon(UsaydIcons.star, color: c.onLamp, size: 28),
            ),
          ),
        ),
      ),
      KidsStationState.upcoming => _disc(
        size: 48,
        fill: c.bgRaised,
        ring: c.line,
        child: Icon(UsaydIcons.lock, color: c.tx3, size: UsaydSize.iconM),
      ),
    };
  }

  Widget _disc({
    required double size,
    required Color fill,
    required Color ring,
    required Widget child,
    Color? shadow,
  }) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: fill,
      border: Border.all(color: ring, width: 4),
      boxShadow: shadow == null
          ? null
          : [BoxShadow(color: shadow, blurRadius: 18)],
    ),
    child: Center(child: child),
  );
}

/// Soft eight-point star behind the current stop.
class _HaloPainter extends CustomPainter {
  const _HaloPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas
      ..drawPath(
        OrnamentGeometry.star8(c, r),
        Paint()..color = color.withValues(alpha: 0.22),
      )
      ..drawPath(
        OrnamentGeometry.star8(c, r * 0.86, rotation: 0.3927),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withValues(alpha: 0.6),
      );
  }

  @override
  bool shouldRepaint(_HaloPainter old) => old.color != color;
}

/// End of the road: a lamp star flag once every station is mastered.
class _FinishNode extends StatelessWidget {
  const _FinishNode({required this.reached});

  final bool reached;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return SizedBox.square(
      dimension: 52,
      child: CustomPaint(
        painter: _FinishPainter(
          fill: reached ? c.lamp : c.bgRaised,
          stroke: reached ? c.brass : c.lineStrong,
        ),
      ),
    );
  }
}

class _FinishPainter extends CustomPainter {
  const _FinishPainter({required this.fill, required this.stroke});

  final Color fill;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final star = OrnamentGeometry.star8(
      size.center(Offset.zero),
      size.shortestSide / 2 - 1,
    );
    canvas
      ..drawPath(star, Paint()..color = fill)
      ..drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = stroke,
      );
  }

  @override
  bool shouldRepaint(_FinishPainter old) =>
      old.fill != fill || old.stroke != stroke;
}

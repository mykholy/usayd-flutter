part of '../skeleton_block.dart';

/// Block colours per surface. The base sits a step off the card and the
/// highlight is a soft sheen over it (warm gold in Kids). On the Night
/// header the blocks are glass.
(Color, Color) _boneColors(BuildContext context, SkeletonTone tone) {
  if (tone == SkeletonTone.night) {
    return (UsaydPalette.glassFillStrong, UsaydPalette.glassHighlight);
  }
  final c = context.tokens;
  final dark = Theme.of(context).brightness == Brightness.dark;
  final base = dark ? c.bgSubtle : Color.lerp(c.bgSubtle, c.bgSunken, 0.75)!;
  // A step lighter than the block, never the card itself, so a lit block
  // keeps its shape.
  final light = dark
      ? Color.lerp(c.bgSubtle, c.tx, 0.1)!
      : Color.lerp(base, c.bgRaised, 0.6)!;
  if (!context.mode.isKids) return (base, light);
  return (base, Color.lerp(light, c.lamp, dark ? 0.12 : 0.18)!);
}

class _Bone extends LeafRenderObjectWidget {
  const _Bone({
    required this.width,
    required this.height,
    required this.radius,
    required this.shimmer,
    required this.base,
    required this.light,
  });

  final double? width;
  final double height;
  final double radius;
  final ShimmerState shimmer;
  final Color base;
  final Color light;

  @override
  _RenderBone createRenderObject(BuildContext context) => _RenderBone(
    width: width,
    height: height,
    radius: radius,
    shimmer: shimmer,
    base: base,
    light: light,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderBone bone) => bone
    ..width = width
    ..height = height
    ..radius = radius
    ..shimmer = shimmer
    ..base = base
    ..light = light;
}

/// Paints one block. The highlight is a tilted band whose position comes
/// from the shared [ShimmerState], measured across the shimmer's box, so
/// neighbouring blocks show the same band at the same place.
class _RenderBone extends RenderBox {
  _RenderBone({
    required double? width,
    required double height,
    required double radius,
    required ShimmerState shimmer,
    required Color base,
    required Color light,
  }) : _width = width,
       _height = height,
       _radius = radius,
       _base = base,
       _light = light,
       _shimmer = shimmer;

  double? _width;
  set width(double? value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  double _radius;
  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  Color _base;
  set base(Color value) {
    if (value == _base) return;
    _base = value;
    markNeedsPaint();
  }

  Color _light;
  set light(Color value) {
    if (value == _light) return;
    _light = value;
    markNeedsPaint();
  }

  ShimmerState _shimmer;
  set shimmer(ShimmerState value) {
    if (value == _shimmer) return;
    if (attached) _shimmer.clock.removeListener(_tick);
    _shimmer = value;
    if (attached) _shimmer.clock.addListener(_tick);
    markNeedsPaint();
  }

  /// Whether the last paint showed the band; while the shimmer rests a
  /// flat block needs no repaint.
  bool _lit = false;

  void _tick() {
    if (_lit || _shimmer.crest != null) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _shimmer.clock.addListener(_tick);
  }

  @override
  void detach() {
    _shimmer.clock.removeListener(_tick);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final w =
        _width ?? (constraints.hasBoundedWidth ? constraints.maxWidth : 0);
    return constraints.constrain(Size(w, _height));
  }

  @override
  bool hitTestSelf(Offset position) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final rect = offset & size;
    final shape = RRect.fromRectAndRadius(
      rect,
      Radius.circular(math.min(_radius, size.shortestSide / 2)),
    );
    final band = _band(offset);
    _lit = band != null;
    final paint = Paint();
    if (band == null) {
      paint.color = _base;
    } else {
      paint.shader = band;
    }
    context.canvas.drawRRect(shape, paint);
  }

  /// The highlight band in this block's paint coordinates, or null while
  /// the shimmer rests.
  ui.Shader? _band(Offset offset) {
    final crest = _shimmer.crest;
    final box = _shimmer.box;
    if (crest == null || box == null || !box.attached) return null;
    final origin = offset - localToGlobal(Offset.zero, ancestor: box);
    final area = origin & box.size;
    final half = math.max(area.width * 0.22, 96.0);
    final travel = area.width + half * 2;
    final rtl = _shimmer.direction == TextDirection.rtl;
    final x = rtl
        ? area.right + half - travel * crest
        : area.left - half + travel * crest;
    // Tilted about 18°, leaning with the direction of travel.
    final tilt = Offset(half, (rtl ? -half : half) * 0.32);
    final centre = Offset(x, area.center.dy);
    return ui.Gradient.linear(
      centre - tilt,
      centre + tilt,
      [_base, _light, _light, _base],
      const [0, 0.46, 0.54, 1],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import 'ornament_geometry.dart';

part 'items/arch_frame_painter.dart';

/// Pointed mihrab arch frame: the [child] is clipped to the arch, then a
/// double brass/lamp outline, a keystone eight-point star and a plinth line
/// are painted over it. Used for approved teacher photos and their safe
/// placeholder. Decorative — the caller supplies the meaning in text.
class ArchFrame extends StatelessWidget {
  const ArchFrame({
    super.key,
    required this.child,
    this.width = 72,
    this.height = 88,
    this.frameColor,
    this.fill,
  });

  final Widget child;
  final double width;
  final double height;

  /// Defaults to lamp on night, brass on parchment.
  final Color? frameColor;

  /// Background inside the arch; defaults to `bgAccentSoft`.
  final Color? fill;

  /// Room for the keystone star above the arch and the stroke.
  static const double _pad = 6;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final frame = frameColor ?? (c.isDark ? c.lamp : c.brass);
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        foregroundPainter: _ArchFramePainter(color: frame, pad: _pad),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_pad, _pad, _pad, _pad / 2),
          child: ClipPath(
            clipper: const _ArchClipper(),
            child: ColoredBox(
              color: fill ?? c.bgAccentSoft,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import 'ornament_geometry.dart';

part 'items/ornate_frame_painter.dart';

/// Illuminated frame drawn around a card (`.u-card.feat` highlight):
/// an outer brass/lamp rule, an inner hairline, a star on each corner and a
/// cartouche star breaking the top rule. Use once per screen to mark the
/// learner's own item (e.g. their current plan) — never to rank options.
class OrnateFrame extends StatelessWidget {
  const OrnateFrame({
    super.key,
    required this.child,
    this.color,
    this.background,
    this.gap = 6,
  });

  final Widget child;

  /// Defaults to lamp on night, brass on parchment.
  final Color? color;

  /// Surface behind the frame, used to break the top rule around the
  /// cartouche. Defaults to `bgPage`.
  final Color? background;

  /// Distance between the frame and the child.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return CustomPaint(
      foregroundPainter: _OrnateFramePainter(
        color: color ?? (c.isDark ? c.lamp : c.brass),
        background: background ?? c.bgPage,
        radius: context.mode.cardRadius + gap,
        gap: gap,
      ),
      child: Padding(padding: EdgeInsets.all(gap), child: child),
    );
  }
}

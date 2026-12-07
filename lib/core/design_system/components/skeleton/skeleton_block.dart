import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';
import 'shimmer.dart';

part 'items/skeleton_bone.dart';

/// A placeholder block (a line, a circle, a chip) in a loading skeleton.
///
/// Lit by the nearest [Shimmer], so a whole skeleton shines as one wave.
/// A block on its own brings its own shimmer. Static with reduced motion.
class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({
    super.key,
    this.width,
    this.height = 14,
    this.radius = UsaydSpace.s8,
  }) : circle = false;

  /// An avatar or icon placeholder.
  const SkeletonBlock.circle({super.key, required double size})
    : width = size,
      height = size,
      radius = 0,
      circle = true;

  /// A pill, the shape of a chip or a small button.
  const SkeletonBlock.chip({super.key, this.width = 72, this.height = 28})
    : radius = UsaydRadius.full,
      circle = false;

  /// Null fills the width it is given.
  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final shimmer = Shimmer.maybeOf(context);
    if (shimmer == null) return Shimmer(child: this);
    final (base, light) = _boneColors(context, shimmer.tone);
    return _Bone(
      width: width,
      height: height,
      radius: circle ? height / 2 : radius,
      shimmer: shimmer,
      base: base,
      light: light,
    );
  }
}

/// A paragraph placeholder: [lines] lines, the last one shorter.
class SkeletonText extends StatelessWidget {
  const SkeletonText({
    super.key,
    this.lines = 2,
    this.lineHeight = 12,
    this.lastLine = 0.6,
  });

  final int lines;
  final double lineHeight;

  /// Width of the last line, as a share of the full width.
  final double lastLine;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: lineHeight * 0.75,
    children: [
      for (var i = 0; i < lines; i++)
        FractionallySizedBox(
          widthFactor: i == lines - 1 && lines > 1 ? lastLine : 1,
          child: SkeletonBlock(height: lineHeight, radius: lineHeight / 2),
        ),
    ],
  );
}

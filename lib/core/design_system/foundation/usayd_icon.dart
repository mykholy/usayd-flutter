import 'package:flutter/widgets.dart';

import '../tokens/usayd_spacing.dart';

/// Lucide icon that mirrors in RTL only when [directional] (back, forward,
/// chevrons, arrows). Logo, play/pause, timelines and clocks never mirror.
class UsaydIcon extends StatelessWidget {
  const UsaydIcon(
    this.icon, {
    super.key,
    this.size = UsaydSize.iconM,
    this.color,
    this.directional = false,
    this.semanticLabel,
  });

  final IconData icon;
  final double size;
  final Color? color;
  final bool directional;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(
      icon,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (!directional || !rtl) return glyph;
    return Transform.flip(flipX: true, child: glyph);
  }
}

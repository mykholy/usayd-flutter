import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icon.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';

/// Circular 44 px glass control for night surfaces (`.u-circ`).
///
/// [label] is required: it is the tooltip and the accessible name.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.directional = false,
    this.toggled,
    this.size = UsaydSize.headerControl,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Mirror the glyph in RTL (back/forward only).
  final bool directional;

  /// Non-null for toggle controls (mic, camera, raise hand).
  final bool? toggled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final active = toggled ?? false;
    // The 44 px circle sits in a larger touch target: the Android minimum
    // (48) or the mode's (Kids 56). A tap around the circle still counts.
    final modeMin = context.mode.minTarget;
    final min = modeMin > UsaydSize.platformTouchMin
        ? modeMin
        : UsaydSize.platformTouchMin;
    final target = size < min ? min : size;
    final control = Tooltip(
      message: label,
      child: Material(
        color: active ? tokens.lamp : UsaydPalette.glassFill,
        shape: CircleBorder(
          side: BorderSide(
            color: active ? tokens.lamp : UsaydPalette.glassBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: UsaydIcon(
                icon,
                directional: directional,
                color: active ? tokens.onLamp : tokens.txOnBrand,
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      toggled: toggled,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onPressed,
        child: SizedBox.square(
          dimension: target,
          child: Center(child: control),
        ),
      ),
    );
  }
}

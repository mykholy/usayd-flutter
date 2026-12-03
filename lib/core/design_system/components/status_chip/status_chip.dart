import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icon.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/chip_tone_colors.dart';

/// Semantic tones (`.u-chip.*`).
enum ChipTone { neutral, ok, warn, err, info, ai, lock, clay, brand, lamp }

/// Status chip: optional icon + text. Colour never carries meaning alone —
/// the label always states the status.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = ChipTone.neutral,
    this.icon,
    this.onNight = false,
  });

  final String label;
  final ChipTone tone;
  final IconData? icon;

  /// Glass variant for night surfaces.
  final bool onNight;

  @override
  Widget build(BuildContext context) {
    final colors = _ChipToneColors.of(context.tokens, tone, onNight: onNight);
    final glyph = icon;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: UsaydSpace.s10,
        vertical: UsaydSpace.s2,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: UsaydSpace.s4,
        children: [
          if (glyph != null)
            UsaydIcon(
              glyph,
              size: UsaydSize.iconS - 2,
              color: colors.foreground,
            ),
          Flexible(
            child: Text(
              label,
              style: context.type.labelS.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../foundation/surface_tone.dart';
import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';

/// Gold count chip on kids heroes (`.k-stars`). Private, non-monetary.
class KidsStarsChip extends StatelessWidget {
  const KidsStarsChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final night = context.onNight;
    final ink = night ? UsaydPalette.kidsGoldSoft : c.tx;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: UsaydSpace.s12,
        vertical: UsaydSpace.s6,
      ),
      decoration: BoxDecoration(
        color: night ? UsaydPalette.kidsGold.withValues(alpha: 0.18) : c.warnBg,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
        border: Border.all(
          color: night ? UsaydPalette.kidsGold.withValues(alpha: 0.4) : c.lamp,
          width: night ? 1 : 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: UsaydSpace.s6,
        children: [
          Icon(
            UsaydIcons.star,
            size: UsaydSize.iconS,
            color: night ? UsaydPalette.kidsGoldSoft : c.warn,
          ),
          Flexible(
            child: Text(
              label,
              style: context.type.labelS.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

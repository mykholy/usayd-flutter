import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';

/// Gold count chip on kids heroes (`.k-stars`). Private, non-monetary.
class KidsStarsChip extends StatelessWidget {
  const KidsStarsChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: UsaydSpace.s12,
      vertical: UsaydSpace.s6,
    ),
    decoration: BoxDecoration(
      color: UsaydPalette.kidsGold.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(UsaydRadius.full),
      border: Border.all(color: UsaydPalette.kidsGold.withValues(alpha: 0.4)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: UsaydSpace.s6,
      children: [
        const Icon(
          UsaydIcons.star,
          size: UsaydSize.iconS,
          color: UsaydPalette.kidsGoldSoft,
        ),
        Flexible(
          child: Text(
            label,
            style: context.type.labelS.copyWith(
              color: UsaydPalette.kidsGoldSoft,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

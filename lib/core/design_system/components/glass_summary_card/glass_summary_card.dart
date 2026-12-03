import 'package:material_ui/material_ui.dart';

import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';

/// Glass summary card on night heroes (`.u-mglass`): 8 % white, 14 % border,
/// radius 20.
class GlassSummaryCard extends StatelessWidget {
  const GlassSummaryCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(
      UsaydSpace.s16,
      UsaydSpace.s12,
      UsaydSpace.s12,
      UsaydSpace.s12,
    ),
    decoration: BoxDecoration(
      color: UsaydPalette.glassFill,
      borderRadius: BorderRadius.circular(UsaydRadius.lg),
      border: Border.all(color: UsaydPalette.glassBorderSoft),
    ),
    child: child,
  );
}

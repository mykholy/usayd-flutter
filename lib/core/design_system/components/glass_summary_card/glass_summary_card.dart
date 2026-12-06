import 'package:material_ui/material_ui.dart';

import '../../foundation/surface_tone.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';

/// Summary card in header heroes: glass on night (`.u-mglass`: 8 % white,
/// 14 % border), a white floating card with a sand hairline on paper.
class GlassSummaryCard extends StatelessWidget {
  const GlassSummaryCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final night = context.onNight;
    final c = context.tokens;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        UsaydSpace.s16,
        UsaydSpace.s12,
        UsaydSpace.s12,
        UsaydSpace.s12,
      ),
      decoration: BoxDecoration(
        color: night ? UsaydPalette.glassFill : c.bgRaised,
        borderRadius: BorderRadius.circular(UsaydRadius.lg),
        border: Border.all(
          color: night ? UsaydPalette.glassBorderSoft : c.line,
        ),
        boxShadow: night ? null : c.sh1,
      ),
      child: child,
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../foundation/surface_tone.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/grab_handle.dart';

/// Content sheet with 32 px top corners and a grab-handle accent
/// (`.u-sheet`): white over the paper header in light, ink in dark.
class ContentSheet extends StatelessWidget {
  const ContentSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.isDark ? tokens.bgPage : tokens.bgRaised,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(UsaydRadius.xl),
        ),
        boxShadow: [
          BoxShadow(
            color: tokens.isDark
                ? Colors.black.withValues(alpha: 0.8)
                : tokens.tx.withValues(alpha: 0.10),
            offset: const Offset(0, -14),
            blurRadius: 34,
            spreadRadius: -20,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          UsaydSpace.gutter,
          UsaydSpace.s14,
          UsaydSpace.gutter,
          UsaydSpace.s20 + bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // The sheet is paper: controls inside it use their paper look.
          children: [
            const _GrabHandle(),
            SurfaceTone(night: false, child: child),
          ],
        ),
      ),
    );
  }
}

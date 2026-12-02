import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/grab_handle.dart';

/// Parchment sheet with 28 px top corners and a grab-handle accent
/// (`.u-sheet`).
class ContentSheet extends StatelessWidget {
  const ContentSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.bgPage,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(UsaydRadius.xl),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: tokens.isDark ? 0.8 : 0.55),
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
          children: [const _GrabHandle(), child],
        ),
      ),
    );
  }
}

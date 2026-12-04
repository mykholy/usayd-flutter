import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

/// Text link (`.u-link`): accent colour, 44 × 44 minimum target.
class UsaydLink extends StatelessWidget {
  const UsaydLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.onNight = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool onNight;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final min = context.mode.minTarget;
    // One node: link + button + label + tap (a bare Semantics(link:) left
    // an empty "link" node around the button's own node).
    return MergeSemantics(
      child: Semantics(
        link: true,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: Size(min, min),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: UsaydSpace.s8,
            ),
            foregroundColor: onNight ? c.lamp : c.txAccent,
            textStyle: context.type.label,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

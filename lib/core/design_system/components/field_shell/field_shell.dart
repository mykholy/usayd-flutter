import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

/// Borderless filled field surface shared by text, password, phone and
/// select fields.
///
/// Rest: soft `bgSubtle` fill, 14 px radius, no border or shadow. Focus:
/// raised fill + 1.5 px focus outline and a faint halo (focus stays
/// visible). Error: tinted fill + error outline. Optional [leading] /
/// [trailing] widgets sit inside the fill without dividers.
class FieldShell extends StatelessWidget {
  const FieldShell({
    super.key,
    required this.child,
    required this.focused,
    this.hasError = false,
    this.enabled = true,
    this.multiline = false,
    this.leading,
    this.leadingWidth = 44,
    this.trailing,
    this.trailingWidth = 48,
  });

  final Widget child;
  final bool focused;
  final bool hasError;
  final bool enabled;
  final bool multiline;

  /// Leading icon, inset from the start edge.
  final Widget? leading;
  final double leadingWidth;

  /// Trailing control (e.g. password reveal).
  final Widget? trailing;
  final double trailingWidth;

  static const double radius = UsaydRadius.md;

  /// Single-line field height.
  static const double height = 48;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final outline = hasError
        ? c.err
        : focused
        ? c.focus
        : Colors.transparent;
    final fill = !enabled
        ? c.bgSunken
        : hasError
        ? Color.alphaBlend(c.errBg.withValues(alpha: 0.55), c.bgSubtle)
        : focused
        ? c.bgRaised
        : c.bgSubtle;
    final lead = leading;
    final trail = trailing;
    return AnimatedContainer(
      duration: context.motion.base,
      curve: Curves.easeOut,
      constraints: BoxConstraints(minHeight: multiline ? 112 : height),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        // Always 1.5 px (transparent at rest) so focus never shifts layout.
        border: Border.all(color: outline, width: 1.5),
        boxShadow: [
          if (focused && enabled)
            BoxShadow(
              color: (hasError ? c.err : c.focus).withValues(alpha: 0.12),
              spreadRadius: 3,
            ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (lead != null)
              Container(
                width: leadingWidth,
                alignment: multiline
                    ? AlignmentDirectional.topEnd
                    : AlignmentDirectional.centerEnd,
                padding: EdgeInsets.only(top: multiline ? UsaydSpace.s12 : 0),
                child: lead,
              ),
            Expanded(child: child),
            if (trail != null) SizedBox(width: trailingWidth, child: trail),
          ],
        ),
      ),
    );
  }
}

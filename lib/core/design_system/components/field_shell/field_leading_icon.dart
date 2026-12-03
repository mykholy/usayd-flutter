import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

/// Icon for a [FieldShell] leading segment: neutral at rest, accent while
/// focused, error tint on error. Decorative — the label names the field.
class FieldLeadingIcon extends StatelessWidget {
  const FieldLeadingIcon({
    super.key,
    required this.icon,
    required this.focused,
    required this.hasError,
  });

  final IconData icon;
  final bool focused;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final fg = hasError
        ? c.err
        : focused
        ? c.txAccent
        : c.tx2;
    return ExcludeSemantics(
      child: Icon(icon, size: UsaydSize.iconM, color: fg),
    );
  }
}

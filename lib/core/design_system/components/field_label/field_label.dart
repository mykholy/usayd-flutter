import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';

/// Form label above a field, with the required marker (`.u-field label`).
/// Excluded from semantics: the field itself carries the accessible name.
class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.text, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final style = context.type.label;
    return ExcludeSemantics(
      child: Text.rich(
        TextSpan(
          text: text,
          style: style.copyWith(color: c.tx),
          children: [
            if (required)
              TextSpan(
                text: ' ${context.l10n.commonRequiredMark}',
                style: style.copyWith(color: c.err),
              ),
          ],
        ),
      ),
    );
  }
}

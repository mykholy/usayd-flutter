import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

/// Checkbox with a label and an optional link to a versioned legal document
/// (`.u-check`). The whole row toggles; minimum 44 px target.
class ConsentCheckbox extends StatelessWidget {
  const ConsentCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.linkLabel,
    this.onLinkTap,
    this.required = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? linkLabel;
  final VoidCallback? onLinkTap;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final link = linkLabel;
    return Row(
      children: [
        Flexible(
          child: MergeSemantics(
            child: InkWell(
              borderRadius: BorderRadius.circular(UsaydRadius.sm),
              onTap: () => onChanged(!value),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: context.mode.minTarget),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: value,
                      onChanged: (v) => onChanged(v ?? false),
                    ),
                    Flexible(
                      child: Text(
                        required
                            ? '$label ${context.l10n.commonRequiredMark}'
                            : label,
                        style: context.type.bodyS.copyWith(color: c.tx),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (link != null)
          TextButton(
            onPressed: onLinkTap,
            child: Text(
              link,
              style: context.type.labelS.copyWith(color: c.txAccent),
            ),
          ),
      ],
    );
  }
}

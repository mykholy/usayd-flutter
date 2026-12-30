import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';

/// A selectable pill (length, hour, slot). Ink when chosen; a disabled one stays
/// visible, struck out, and says why to screen readers.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.semanticsLabel,
    this.sub,
  });

  final String label;
  final String? sub;
  final String? semanticsLabel;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final enabled = onTap != null;
    final fg = selected ? c.txOnBrand : (enabled ? c.tx : c.tx2);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.act : c.bgRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(UsaydRadius.full),
          side: BorderSide(color: selected ? c.act : c.line),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: UsaydSize.platformTouchMin,
              minWidth: 76,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: UsaydSpace.s16,
                vertical: UsaydSpace.s8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: context.type.label.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      decoration: enabled ? null : TextDecoration.lineThrough,
                    ),
                  ),
                  if (sub != null)
                    Text(sub!, style: context.type.caption.copyWith(color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

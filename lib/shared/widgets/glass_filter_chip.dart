import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import 'context_format.dart';

/// Glass pill in a night header; the selected one is lit with the lamp
/// colour.
class GlassFilterChip extends StatelessWidget {
  const GlassFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count = 0,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final motion = context.motion;
    final fg = selected ? c.onLamp : UsaydPalette.nightText;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: count > 0
          ? [
              label,
              context.fmt.count(count),
            ].join(context.isArabic ? '، ' : ', ')
          : label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.mode.minTarget),
          child: Center(
            child: AnimatedContainer(
              duration: motion.base,
              curve: UsaydMotion.standardCurve,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: UsaydSpace.s14,
                vertical: UsaydSpace.s6,
              ),
              decoration: BoxDecoration(
                color: selected ? c.lamp : UsaydPalette.glassFill,
                borderRadius: BorderRadius.circular(UsaydRadius.full),
                border: Border.all(
                  color: selected ? c.lamp : UsaydPalette.glassBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: UsaydSpace.s6,
                children: [
                  Text(label, style: t.label.copyWith(color: fg)),
                  if (count > 0)
                    Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      padding: const EdgeInsets.symmetric(
                        horizontal: UsaydSpace.s6,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? c.onLamp : c.lamp,
                        borderRadius: BorderRadius.circular(UsaydRadius.full),
                      ),
                      child: Text(
                        context.fmt.count(count),
                        textAlign: TextAlign.center,
                        style: t.labelS.copyWith(
                          color: selected ? c.lamp : c.onLamp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

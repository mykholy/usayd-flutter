part of '../password_field.dart';

/// One requirement: hollow circle → green check (scale-in) when met.
/// Exposed to assistive tech as a checked / unchecked item.
class _PasswordRuleRow extends StatelessWidget {
  const _PasswordRuleRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Semantics(
      checked: met,
      label: label,
      excludeSemantics: true,
      child: Row(
        spacing: UsaydSpace.s8,
        children: [
          AnimatedSwitcher(
            duration: context.motion.base,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              met ? UsaydIcons.circleCheck : UsaydIcons.circle,
              key: ValueKey(met),
              size: UsaydSize.iconS,
              color: met ? c.ok : c.tx3,
            ),
          ),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: context.motion.base,
              style: context.type.caption.copyWith(
                color: met ? c.tx : c.tx2,
                fontWeight: met ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(label),
            ),
          ),
        ],
      ),
    );
  }
}

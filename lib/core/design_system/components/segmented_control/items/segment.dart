part of '../segmented_control.dart';

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.expand,
    this.icon,
    this.badge,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool expand;
  final IconData? icon;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final glyph = icon;
    final count = badge;
    final ink = selected ? c.tx : c.tx2;
    final segment = Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: count == null ? label : '$label, $count',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.bgRaised : Colors.transparent,
        borderRadius: BorderRadius.circular(UsaydRadius.md - 3),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(UsaydRadius.md - 3),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: context.mode.minTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s14),
              child: Center(
                widthFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: UsaydSpace.s6,
                  children: [
                    if (glyph != null)
                      Icon(
                        glyph,
                        size: UsaydSize.iconS,
                        color: selected ? c.txBrand : c.tx2,
                      ),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: context.type.labelS.copyWith(color: ink),
                      ),
                    ),
                    if (count != null)
                      _CountPill(text: count, selected: selected),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return expand ? Expanded(child: segment) : Flexible(child: segment);
  }
}

/// Small count after a segment label: brand-tinted when selected.
class _CountPill extends StatelessWidget {
  const _CountPill({required this.text, required this.selected});

  final String text;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s6),
      decoration: BoxDecoration(
        color: selected ? c.bgBrandSoft : c.bgRaised,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.type.caption.copyWith(
          color: selected ? c.txBrand : c.tx2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

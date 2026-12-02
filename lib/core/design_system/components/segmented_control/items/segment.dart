part of '../segmented_control.dart';

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.expand,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final segment = Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: label,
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
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.type.labelS.copyWith(
                    color: selected ? c.tx : c.tx2,
                  ),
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

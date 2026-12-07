part of '../usayd_tab_bar.dart';

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final UsaydTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final kids = context.mode.isKids;
    const iconSize = UsaydSize.iconL;
    final label = context.type.caption.copyWith(fontSize: 11.5);
    final motion = context.motion;
    // Kids tabs meet the mode's 56 px target (bar 70 px, AGE_ADAPTIVE_UI).
    final minHeight = context.mode.minTarget > UsaydSize.tabBarMin
        ? context.mode.minTarget
        : UsaydSize.tabBarMin;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(UsaydRadius.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: UsaydSpace.s2,
            children: [
              AnimatedContainer(
                duration: motion.base,
                padding: const EdgeInsets.symmetric(
                  horizontal: UsaydSpace.s14,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? (kids ? c.lamp : c.act)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(UsaydRadius.full),
                ),
                child: Icon(
                  item.icon,
                  size: iconSize,
                  color: selected ? (kids ? c.onLamp : c.onAct) : c.tx2,
                ),
              ),
              Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: label.copyWith(
                  color: selected ? c.tx : c.tx2,
                  fontWeight: selected ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

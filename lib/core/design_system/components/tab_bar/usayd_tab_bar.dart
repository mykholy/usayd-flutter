import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/tab_item.dart';

/// One destination of [UsaydTabBar].
class UsaydTabItem {
  const UsaydTabItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Bottom tab bar (`.u-tabbar`): pill highlight behind the active icon,
/// labels always visible, 48 px minimum plus safe area.
class UsaydTabBar extends StatelessWidget {
  const UsaydTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<UsaydTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.commonBottomNav,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgRaised,
          border: Border(top: BorderSide(color: c.line)),
          boxShadow: [
            BoxShadow(
              color: c.bgBrand.withValues(alpha: 0.35),
              offset: const Offset(0, -8),
              blurRadius: 24,
              spreadRadius: -16,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            UsaydSpace.s4,
            UsaydSpace.s6,
            UsaydSpace.s4,
            bottom > 0 ? bottom : UsaydSpace.s8,
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _TabItem(
                    item: items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

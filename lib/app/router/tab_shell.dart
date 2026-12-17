import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../features/subscription/presentation/price_change_gate.dart';

/// Which tab set a shell shows (§7.2).
enum ShellKind { learner, teacher, kids }

/// Bottom-tab shell around a [StatefulNavigationShell].
class TabShell extends StatelessWidget {
  const TabShell({super.key, required this.shell, required this.kind});

  final StatefulNavigationShell shell;
  final ShellKind kind;

  static List<UsaydTabItem> itemsFor(ShellKind kind, AppLocalizations l10n) =>
      switch (kind) {
        ShellKind.learner => [
          UsaydTabItem(icon: UsaydIcons.house, label: l10n.tabToday),
          UsaydTabItem(icon: UsaydIcons.map, label: l10n.tabMemory),
          UsaydTabItem(icon: UsaydIcons.calendarClock, label: l10n.tabLessons),
          UsaydTabItem(icon: UsaydIcons.trophy, label: l10n.tabChallenges),
          UsaydTabItem(icon: UsaydIcons.user, label: l10n.tabAccount),
        ],
        ShellKind.teacher => [
          UsaydTabItem(icon: UsaydIcons.house, label: l10n.tabToday),
          UsaydTabItem(icon: UsaydIcons.fileText, label: l10n.tabReports),
          UsaydTabItem(icon: UsaydIcons.user, label: l10n.tabAccount),
        ],
        ShellKind.kids => [
          UsaydTabItem(icon: UsaydIcons.sparkles, label: l10n.tabKidsMission),
          UsaydTabItem(icon: UsaydIcons.map, label: l10n.tabKidsPath),
          UsaydTabItem(icon: UsaydIcons.star, label: l10n.tabKidsStars),
          UsaydTabItem(icon: UsaydIcons.smile, label: l10n.tabKidsMe),
        ],
      };

  @override
  Widget build(BuildContext context) {
    final tabs = Scaffold(
      body: shell,
      bottomNavigationBar: UsaydTabBar(
        items: itemsFor(kind, context.l10n),
        currentIndex: shell.currentIndex,
        onTap: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
    // A renewal price change must be answered (USYD-780).
    return kind == ShellKind.learner ? PriceChangeGate(child: tabs) : tabs;
  }
}

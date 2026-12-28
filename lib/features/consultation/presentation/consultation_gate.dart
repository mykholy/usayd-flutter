import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../auth/presentation/child_account.dart';

/// Wraps every consultation screen (USYD-795). For a child (Kids, or a minor
/// in limited mode) the screen underneath is never built, so no teacher,
/// price, hold or payment is loaded. The route guard sends a child home first;
/// this is the second lock. It says nothing about asking a guardian: whether a
/// child may book at all is not decided (USYD-808 F7).
class ConsultationGate extends StatelessWidget {
  const ConsultationGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.isChildAccount) return child;
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-019-CLOSED',
      header: NightHeader(
        title: l10n.consultationClosedTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.home),
      ),
      body: InlineAlert(
        title: l10n.consultationClosedTitle,
        body: l10n.consultationClosedBody,
        tone: AlertTone.lock,
      ),
    );
  }
}

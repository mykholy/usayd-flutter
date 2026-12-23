import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../auth/presentation/child_account.dart';
import '../../guardian/presentation/ask_guardian_card.dart';

/// Wraps a money screen (billing, schedule, review, welcome). For a child
/// (Kids, or a minor in limited mode) the screen underneath is never built, so
/// it can never load, hold or quote anything: the child sees the friendly
/// “Ask your guardian” instead (USYD-783). The route guard sends a child home
/// first; this is the second lock.
class ChildMoneyGate extends StatelessWidget {
  const ChildMoneyGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      context.isChildAccount ? const _AskGuardianScreen() : child;
}

class _AskGuardianScreen extends StatelessWidget {
  const _AskGuardianScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-018-GUARDIAN',
      header: NightHeader(
        title: l10n.planGuardianTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.home),
      ),
      body: sl<FeatureFlags>().guardianConsentV1
          ? const AskGuardianCard()
          : InlineAlert(
              title: l10n.planGuardianTitle,
              body: l10n.planGuardianBody,
              tone: AlertTone.lock,
            ),
    );
  }
}

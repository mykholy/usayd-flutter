import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/routing/app_route.dart';

/// Placeholder for destinations that exist only on the web portal
/// (UX-AUTH-001/004, UX-LEARNER-008/014/021/025, UX-TEACHER-001/006,
/// UX-PUBLIC-011). No WebView to unknown URLs.
class WebFallbackScreen extends StatelessWidget {
  const WebFallbackScreen({super.key, required this.destination});

  final WebDestination? destination;

  static String titleFor(WebDestination? d, AppLocalizations l10n) =>
      switch (d) {
        WebDestination.signup => l10n.loginCreateAccount,
        WebDestination.passwordRecovery => l10n.loginForgot,
        WebDestination.booking => l10n.scheduleBook,
        WebDestination.revision => l10n.memoryReviewNow,
        WebDestination.competitionDetail => l10n.compDetails,
        WebDestination.competitionAppeal => l10n.compRequestReview,
        WebDestination.teacherClassroom => l10n.teacherStart,
        WebDestination.teacherSignIn => l10n.loginTeacher,
        WebDestination.plans => l10n.homePlansTitle,
        WebDestination.teachers => l10n.homeTeachersTitle,
        WebDestination.support || null => l10n.commonHelpSupport,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = titleFor(destination, l10n);
    return UsaydMobileScaffold(
      screenId: destination?.screenId ?? 'WEB-FALLBACK',
      header: NightHeader(
        title: title,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.splash),
      ),
      body: StatePanel(
        kind: StatePanelKind.empty,
        title: title,
        body: l10n.webFallbackBody,
      ),
    );
  }
}

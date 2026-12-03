part of '../screen_state_view.dart';

/// 403 panel. No “Request access” (no API, D-38): links to the role home,
/// or to support when already home. Never reveals that a record exists.
class _DeniedPanel extends StatelessWidget {
  const _DeniedPanel({required this.isHome});

  final bool isHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scope = RoleScope.maybeOf(context);
    final teacher = scope?.isTeacher ?? false;
    final target = isHome ? scope?.supportRoute : scope?.homeRoute;
    return StatePanel(
      kind: StatePanelKind.denied,
      title: teacher
          ? l10n.stateDeniedTitleTeacher
          : l10n.stateDeniedTitleLearner,
      body: teacher ? l10n.stateDeniedBodyTeacher : l10n.stateDeniedBodyLearner,
      actionLabel: isHome ? l10n.stateContactSupport : l10n.stateBackToHome,
      onAction: target == null ? null : () => context.go(target),
    );
  }
}

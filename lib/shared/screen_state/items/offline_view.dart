part of '../screen_state_view.dart';

/// Offline: last cached copy under a persistent banner, or the offline panel.
class _OfflineView<T> extends StatelessWidget {
  const _OfflineView({
    required this.cached,
    required this.data,
    required this.onReconnect,
  });

  final T? cached;
  final Widget Function(T data) data;
  final VoidCallback onReconnect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final teacher = RoleScope.maybeOf(context)?.isTeacher ?? false;
    final copy = cached;
    if (copy == null) {
      return StatePanel(
        kind: StatePanelKind.offline,
        title: l10n.stateOfflineTitle,
        body: teacher
            ? l10n.stateOfflineBodyTeacher
            : l10n.stateOfflineBodyLearner,
        actionLabel: l10n.stateReconnect,
        onAction: onReconnect,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        OfflineBanner(
          teacher: teacher,
          action: UsaydLink(label: l10n.stateReconnect, onPressed: onReconnect),
        ),
        data(copy),
      ],
    );
  }
}

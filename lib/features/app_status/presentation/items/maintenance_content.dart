part of '../app_gate_screen.dart';

/// Maintenance: the dashboard's message (or the default), the expected end
/// in the user's time zone, “Retry”, and the promise to open by itself.
class _MaintenanceContent extends StatelessWidget {
  const _MaintenanceContent({required this.value, required this.onRetry});

  final AppGateValue value;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = value.status.maintenanceMessage;
    final endsAt = value.status.maintenanceEndsAt;
    final zone = sl<AppPreferencesCubit>().state.data.timezone;
    return _GateLayout(
      icon: UsaydIcons.wrench,
      title: l10n.gateMaintenanceTitle,
      body: message == null ? l10n.gateMaintenanceBody : context.loc(message),
      details: [
        if (endsAt != null)
          _GatePill(
            icon: UsaydIcons.clock,
            label: l10n.gateMaintenanceUntil(context.fmt.time(endsAt, zone)),
          ),
      ],
      action: _RetryButton(onRetry: onRetry, checking: value.checking),
      footnote: l10n.gateMaintenanceAuto,
    );
  }
}

/// Retry: a glass button on night, an outlined one on paper.
class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.onRetry, required this.checking});

  final VoidCallback onRetry;
  final bool checking;

  @override
  Widget build(BuildContext context) => UsaydButton(
    label: context.l10n.stateRetry,
    onPressed: onRetry,
    variant: context.onNight
        ? UsaydButtonVariant.secondaryOnNight
        : UsaydButtonVariant.secondary,
    size: UsaydButtonSize.lg,
    icon: UsaydIcons.refreshCw,
    loading: checking,
    expand: true,
  );
}

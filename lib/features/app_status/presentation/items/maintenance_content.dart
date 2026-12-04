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
      action: UsaydButton(
        label: l10n.stateRetry,
        onPressed: onRetry,
        variant: UsaydButtonVariant.secondaryOnNight,
        size: UsaydButtonSize.lg,
        icon: UsaydIcons.refreshCw,
        loading: value.checking,
        expand: true,
      ),
      footnote: l10n.gateMaintenanceAuto,
    );
  }
}

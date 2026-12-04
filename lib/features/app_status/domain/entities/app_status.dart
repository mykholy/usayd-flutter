import '../../../../core/contracts/api_contract.dart';
import 'app_version.dart';

/// The app status set in the dashboard (USYD-752 / USYD-753), for this
/// platform. Every field is optional: a missing field never blocks anyone.
class AppStatus {
  const AppStatus({
    this.maintenance = false,
    this.maintenanceMessage,
    this.maintenanceEndsAt,
    this.minimumVersion,
    this.latestVersion,
    this.storeUrl,
    this.releaseNotes,
  });

  /// Nothing set: the gate stays open.
  static const open = AppStatus();

  final bool maintenance;
  final LocalizedText? maintenanceMessage;
  final DateTime? maintenanceEndsAt;

  /// Below it the app must update (force update).
  final AppVersion? minimumVersion;

  /// Below it (and at or above the minimum) an update is offered.
  final AppVersion? latestVersion;
  final String? storeUrl;
  final LocalizedText? releaseNotes;
}

/// What the gate shows, strongest first.
enum AppGate {
  /// Full screen, blocking: the server is in maintenance.
  maintenance,

  /// Full screen, blocking: this version is below the minimum.
  forceUpdate,

  /// A dismissible sheet: a newer version exists.
  optionalUpdate,

  /// Nothing.
  open,
}

/// Decides the gate: maintenance, then force update, then optional update.
///
/// [cachedMinimum] is the last minimum version this device saw. Pass it only
/// when the status could not be loaded: it still forces the update then, so
/// going offline cannot bypass it. A loaded status replaces it, so clearing
/// the minimum in the dashboard releases everyone. Maintenance is never
/// assumed from the past. [snoozedUntil] is when “Later” ends for
/// [AppStatus.latestVersion].
AppGate decideGate({
  required AppStatus status,
  required AppVersion current,
  AppVersion? cachedMinimum,
  DateTime? snoozedUntil,
  required DateTime now,
}) {
  if (status.maintenance) return AppGate.maintenance;
  final minimum = status.minimumVersion ?? cachedMinimum;
  if (minimum != null && current < minimum) return AppGate.forceUpdate;
  final latest = status.latestVersion;
  if (latest != null && current < latest) {
    final snoozed = snoozedUntil != null && now.isBefore(snoozedUntil);
    if (!snoozed) return AppGate.optionalUpdate;
  }
  return AppGate.open;
}

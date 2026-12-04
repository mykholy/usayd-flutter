import '../../../../core/contracts/api_contract.dart';
import '../entities/app_status.dart';
import '../entities/app_version.dart';

/// Data port for the app status gate (USYD-755).
abstract interface class AppStatusRepository {
  /// The status for this platform and version, or null when there is no
  /// status to read. PROPOSED (USYD-752): with `proposed_api_v1` off it is
  /// null and nothing is sent.
  @ProposedApi('USYD-752', 'get__api_v1_app_status')
  Future<AppStatus?> getStatus();

  /// The last minimum version this device saw (survives restarts).
  Future<AppVersion?> cachedMinimum();

  Future<void> saveMinimum(AppVersion? minimum);

  /// When “Later” ends for [version], if it was snoozed.
  Future<DateTime?> snoozedUntil(AppVersion version);

  Future<void> snooze(AppVersion version, DateTime until);
}

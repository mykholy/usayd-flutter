import '../../features/privacy/data/datasources/privacy_remote_data_source.dart';
import '../../features/privacy/domain/device_permissions.dart';
import '../../features/privacy/domain/repositories/privacy_repository.dart';
import 'fixture_scenario.dart';

/// SAMPLE data requests (dev flavor only): nothing is exported or deleted.
class FixturePrivacyDataSource implements PrivacyRemoteDataSource {
  FixturePrivacyDataSource(this.scenario);

  final FixtureScenario scenario;
  final _pending = <DataRequestKind>{};

  /// Tests: every request's key, in order.
  final keys = <String>[];

  @override
  Future<Set<DataRequestKind>> pending() => scenario.run(() => {..._pending});

  @override
  Future<void> request(DataRequestKind kind, {required String idempotencyKey}) {
    keys.add(idempotencyKey);
    return scenario.run(() => _pending.add(kind));
  }
}

/// SAMPLE permission states.
class FixtureDevicePermissions implements DevicePermissions {
  /// Tests: how often the system settings were opened.
  int opened = 0;

  @override
  Future<Map<DevicePermission, PermissionState>> statuses() async => {
    DevicePermission.microphone: PermissionState.granted,
    DevicePermission.camera: PermissionState.notAsked,
    DevicePermission.notifications: PermissionState.denied,
  };

  @override
  Future<bool> openSettings() async {
    opened++;
    return true;
  }
}

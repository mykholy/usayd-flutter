import '../domain/device_permissions.dart';

/// Until a permission package is reviewed and added: states are unknown and
/// nothing pretends to open the settings.
class UnavailableDevicePermissions implements DevicePermissions {
  const UnavailableDevicePermissions();

  @override
  Future<Map<DevicePermission, PermissionState>> statuses() async => {
    for (final p in DevicePermission.values) p: PermissionState.unknown,
  };

  @override
  Future<bool> openSettings() async => false;
}

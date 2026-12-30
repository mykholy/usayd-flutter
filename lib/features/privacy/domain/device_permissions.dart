/// The permissions the app explains (USYD-760).
enum DevicePermission { microphone, camera, notifications }

/// [unknown]: this build cannot read it.
enum PermissionState { granted, denied, notAsked, unknown }

/// Port to the platform's permissions. It only reads and opens the system
/// settings: nothing here asks for a permission.
abstract interface class DevicePermissions {
  Future<Map<DevicePermission, PermissionState>> statuses();

  /// False when the settings could not be opened.
  Future<bool> openSettings();
}

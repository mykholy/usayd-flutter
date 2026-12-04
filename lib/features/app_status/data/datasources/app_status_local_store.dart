import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small key-value store for the gate (cached minimum version, “Later”).
abstract interface class AppStatusLocalStore {
  Future<String?> read(String key);

  /// Deletes the key when [value] is null.
  Future<void> write(String key, String? value);
}

/// On the device (Keychain / encrypted shared preferences), so a user cannot
/// clear the cached minimum version by editing a plain file.
class SecureAppStatusLocalStore implements AppStatusLocalStore {
  const SecureAppStatusLocalStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _prefix = 'usayd_app_status_v1_';

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: '$_prefix$key');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String? value) async {
    try {
      if (value == null) {
        await _storage.delete(key: '$_prefix$key');
      } else {
        await _storage.write(key: '$_prefix$key', value: value);
      }
    } catch (_) {
      // Best effort: the gate works without its cache.
    }
  }
}

/// In memory (sample data, tests).
class InMemoryAppStatusLocalStore implements AppStatusLocalStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

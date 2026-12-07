import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/repositories/onboarding_store.dart';

/// On the device (Keychain / encrypted shared preferences). A failed read
/// counts as seen, so a storage error never blocks sign-in.
class SecureOnboardingStore implements OnboardingStore {
  const SecureOnboardingStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'usayd_onboarding_v1_seen';

  @override
  Future<bool> seen() async {
    try {
      return await _storage.read(key: _key) == 'true';
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> markSeen() async {
    try {
      await _storage.write(key: _key, value: 'true');
    } catch (_) {
      // Best effort: the pages show again next time.
    }
  }
}

/// In memory (sample data, tests).
class InMemoryOnboardingStore implements OnboardingStore {
  InMemoryOnboardingStore({this.value = false});

  bool value;

  @override
  Future<bool> seen() async => value;

  @override
  Future<void> markSeen() async => value = true;
}

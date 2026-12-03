import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'crash_reporter.dart';
import 'telemetry_sanitizer.dart';

/// Firebase Crashlytics adapter. No user identifier or custom keys are set:
/// reports carry the sanitized error, stack trace and device metadata only.
final class FirebaseCrashReporter implements CrashReporter {
  const FirebaseCrashReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> setCollectionEnabled(bool enabled) =>
      _crashlytics.setCrashlyticsCollectionEnabled(enabled);

  @override
  Future<void> recordError(
    SanitizedError error,
    StackTrace stack, {
    required bool fatal,
    String? reason,
  }) => _crashlytics.recordError(
    error,
    stack,
    reason: reason,
    fatal: fatal,
    printDetails: false,
  );

  @override
  Future<void> log(String message) => _crashlytics.log(message);

  @override
  void crash() => _crashlytics.crash();
}

/// Connects to this build's native Firebase config (per flavor, see
/// docs/FIREBASE_CRASHLYTICS.md). Returns null when the build has none or
/// when the iOS config belongs to another flavor than [expectedAppId].
Future<CrashReporter?> connectFirebaseCrashlytics({
  required String expectedAppId,
}) async {
  try {
    final app = await Firebase.initializeApp();
    final bundleId = app.options.iosBundleId;
    if (bundleId != null && bundleId != expectedAppId) {
      if (kDebugMode) {
        debugPrint('Firebase config is for $bundleId, not $expectedAppId');
      }
      return null;
    }
    return FirebaseCrashReporter(FirebaseCrashlytics.instance);
  } on Object catch (error) {
    if (kDebugMode) debugPrint('Firebase is not configured: $error');
    return null;
  }
}

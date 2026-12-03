import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';

import 'firebase_crash_reporter.dart';
import 'firebase_performance_monitor.dart';
import 'telemetry.dart';

/// Connects to this build's native Firebase config (per flavor, see
/// docs/FIREBASE_CRASHLYTICS.md). Returns null when the build has none or
/// when the iOS config belongs to another flavor than [expectedAppId].
Future<TelemetrySinks?> connectFirebaseTelemetry({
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
    return (
      crash: FirebaseCrashReporter(FirebaseCrashlytics.instance),
      performance: FirebasePerformanceMonitor(FirebasePerformance.instance),
    );
  } on Object catch (error) {
    if (kDebugMode) debugPrint('Firebase is not configured: $error');
    return null;
  }
}

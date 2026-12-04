/// Sink for Performance Monitoring. App code goes through `Telemetry`
/// (`startTrace`, `startHttpMetric`), which applies the collection policy
/// and sanitizes URLs first.
abstract interface class PerformanceMonitor {
  /// Turns native collection on or off; it starts off (AndroidManifest /
  /// Info.plist `firebase_performance_collection_enabled`).
  Future<void> setCollectionEnabled(bool enabled);

  /// [name]: constant, at most 100 characters, no leading underscore.
  TraceSpan startTrace(String name);

  /// [url] is already sanitized (no query, IDs replaced).
  HttpSpan startHttpMetric(String url, String method);
}

abstract interface class TraceSpan {
  /// Ends the trace. Later calls are ignored.
  void stop();
}

abstract interface class HttpSpan {
  /// Ends the request metric. Later calls are ignored.
  void stop({
    int? statusCode,
    int? requestBytes,
    int? responseBytes,
    String? contentType,
  });
}

/// Used when the build has no Firebase config, while collection is off, and
/// in tests.
final class NoopPerformanceMonitor implements PerformanceMonitor {
  const NoopPerformanceMonitor();

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  TraceSpan startTrace(String name) => const NoopSpan();

  @override
  HttpSpan startHttpMetric(String url, String method) => const NoopSpan();
}

final class NoopSpan implements TraceSpan, HttpSpan {
  const NoopSpan();

  @override
  void stop({
    int? statusCode,
    int? requestBytes,
    int? responseBytes,
    String? contentType,
  }) {}
}

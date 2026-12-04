import 'package:firebase_performance/firebase_performance.dart';

import 'performance_monitor.dart';

/// Firebase Performance Monitoring adapter. No custom attributes are set:
/// traces carry their constant name and duration, request metrics the
/// sanitized URL, method, status and sizes.
final class FirebasePerformanceMonitor implements PerformanceMonitor {
  const FirebasePerformanceMonitor(this._performance);

  final FirebasePerformance _performance;

  @override
  Future<void> setCollectionEnabled(bool enabled) =>
      _performance.setPerformanceCollectionEnabled(enabled);

  @override
  TraceSpan startTrace(String name) {
    final trace = _performance.newTrace(name);
    return _FirebaseTrace(trace, trace.start());
  }

  @override
  HttpSpan startHttpMetric(String url, String method) {
    final metric = _performance.newHttpMetric(url, _httpMethod(method));
    return _FirebaseHttpMetric(metric, metric.start());
  }

  static HttpMethod _httpMethod(String method) => HttpMethod.values.firstWhere(
    (m) => m.name.toUpperCase() == method.toUpperCase(),
    orElse: () => HttpMethod.Get,
  );
}

final class _FirebaseTrace implements TraceSpan {
  _FirebaseTrace(this._trace, this._started);

  final Trace _trace;
  final Future<void> _started;
  var _stopped = false;

  @override
  void stop() {
    if (_stopped) return;
    _stopped = true;
    _started.then((_) => _trace.stop()).ignore();
  }
}

final class _FirebaseHttpMetric implements HttpSpan {
  _FirebaseHttpMetric(this._metric, this._started);

  final HttpMetric _metric;
  final Future<void> _started;
  var _stopped = false;

  @override
  void stop({
    int? statusCode,
    int? requestBytes,
    int? responseBytes,
    String? contentType,
  }) {
    if (_stopped) return;
    _stopped = true;
    _metric
      ..httpResponseCode = statusCode
      ..requestPayloadSize = requestBytes
      ..responsePayloadSize = responseBytes
      ..responseContentType = contentType;
    _started.then((_) => _metric.stop()).ignore();
  }
}

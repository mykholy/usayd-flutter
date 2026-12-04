import 'dart:async';

import 'package:http/http.dart' as http;

import 'telemetry.dart';

/// Measures each request with Performance Monitoring while collection is
/// on: from send until the response body has been read, with status code,
/// sizes and content type. Requests from Dart are invisible to Firebase's
/// automatic (native) network monitoring, so the API client uses this.
class PerformanceHttpClient extends http.BaseClient {
  PerformanceHttpClient([http.Client? inner]) : _inner = inner ?? http.Client();

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final metric = Telemetry.startHttpMetric(request.url, request.method);
    final http.StreamedResponse response;
    try {
      response = await _inner.send(request);
    } catch (_) {
      metric.stop(requestBytes: request.contentLength);
      rethrow;
    }

    var received = 0;
    void finish() => metric.stop(
      statusCode: response.statusCode,
      requestBytes: request.contentLength,
      responseBytes: response.contentLength ?? received,
      contentType: response.headers['content-type'],
    );

    final body = response.stream.transform(
      StreamTransformer<List<int>, List<int>>.fromHandlers(
        handleData: (chunk, sink) {
          received += chunk.length;
          sink.add(chunk);
        },
        handleError: (error, stack, sink) {
          finish();
          sink.addError(error, stack);
        },
        handleDone: (sink) {
          finish();
          sink.close();
        },
      ),
    );
    return http.StreamedResponse(
      body,
      response.statusCode,
      contentLength: response.contentLength,
      request: response.request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();
}

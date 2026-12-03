import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:usayd_flutter/core/telemetry/performance_http_client.dart';
import 'package:usayd_flutter/core/telemetry/telemetry.dart';

import '../../helpers/fake_telemetry.dart';

void main() {
  late FakePerformanceMonitor performance;

  Future<void> install({required bool collect}) {
    performance = FakePerformanceMonitor();
    return Telemetry.install(
      FakeCrashReporter(),
      performance: performance,
      collect: collect,
    );
  }

  tearDown(Telemetry.reset);

  test('measures a request until its body is read', () async {
    await install(collect: true);
    final client = PerformanceHttpClient(
      MockClient(
        (request) async => http.Response(
          '{"data":[1,2,3]}',
          200,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );

    final response = await client.post(
      Uri.parse('https://api.usayd.academy/api/v1/bookings/42?page=2'),
      body: jsonEncode({'note': 'سورة'}),
    );

    expect(response.body, '{"data":[1,2,3]}');
    final metric = performance.requests.single;
    expect(metric.url, 'https://api.usayd.academy/api/v1/bookings/{id}');
    expect(metric.method, 'POST');
    expect(metric.statusCode, 200);
    expect(metric.responseBytes, 16);
    expect(metric.requestBytes, greaterThan(0));
    expect(metric.contentType, 'application/json');
    expect(metric.stops, 1);
  });

  test('stops the metric and rethrows when the request fails', () async {
    await install(collect: true);
    final client = PerformanceHttpClient(
      MockClient((_) => Future.error(http.ClientException('offline'))),
    );

    await expectLater(
      client.get(Uri.parse('https://api.usayd.academy/api/v1/me')),
      throwsA(isA<http.ClientException>()),
    );

    final metric = performance.requests.single;
    expect(metric.stops, 1);
    expect(metric.statusCode, isNull);
  });

  test('records nothing while collection is off', () async {
    await install(collect: false);
    final client = PerformanceHttpClient(
      MockClient((_) async => http.Response('ok', 200)),
    );

    final response = await client.get(Uri.parse('https://x.test/api/v1/me'));

    expect(response.body, 'ok');
    expect(performance.requests, isEmpty);
  });
}

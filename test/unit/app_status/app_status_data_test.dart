import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:usayd_flutter/core/app_info/app_build_info.dart';
import 'package:usayd_flutter/core/app_info/app_gate_http_client.dart';
import 'package:usayd_flutter/core/app_info/app_gate_signals.dart';
import 'package:usayd_flutter/core/app_info/store_launcher.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/features/app_status/data/datasources/app_status_remote_data_source.dart';
import 'package:usayd_flutter/features/app_status/domain/entities/app_version.dart';

/// USYD-755: the proposed status call, its payload, the headers and the
/// 426 / 503 signals.
void main() {
  const build = AppBuildInfo(
    version: '1.3.0',
    buildNumber: '7',
    platform: 'android',
    packageName: 'academy.usayd.learner',
  );

  group('parseAppStatus', () {
    const full = {
      'maintenance': {
        'active': true,
        'message': {'ar': 'صيانة', 'en': 'Maintenance'},
        'endsAt': '2026-12-05T03:00:00Z',
      },
      'update': {
        'minimumVersion': '1.2.0',
        'latestVersion': '1.4.0',
        'storeUrl': 'https://play.google.com/store/apps/details?id=x',
        'releaseNotes': {'en': 'Fixes'},
      },
    };

    test('reads the USYD-752 payload, bare or under data', () {
      for (final json in [
        full,
        {'data': full},
      ]) {
        final s = parseAppStatus(json);
        expect(s.maintenance, isTrue);
        expect(s.maintenanceMessage!.of('ar'), 'صيانة');
        expect(s.maintenanceEndsAt, DateTime.utc(2026, 12, 5, 3));
        expect(s.minimumVersion, const AppVersion(1, 2));
        expect(s.latestVersion, const AppVersion(1, 4));
        expect(s.storeUrl, startsWith('https://play.google.com/'));
        expect(s.releaseNotes!.of('ar'), 'Fixes', reason: 'falls back');
      }
    });

    test('ignores wrong types instead of failing', () {
      final s = parseAppStatus({
        'maintenance': {'active': 'yes', 'endsAt': 42, 'message': 'x'},
        'update': {'minimumVersion': 3, 'latestVersion': 'soon'},
      });
      expect(s.maintenance, isFalse);
      expect(s.maintenanceEndsAt, isNull);
      expect(s.maintenanceMessage, isNull);
      expect(s.minimumVersion, isNull);
      expect(s.latestVersion, isNull);
      expect(parseAppStatus({}).maintenance, isFalse);
    });

    test('opens only https store links', () {
      for (final url in [
        'http://play.google.com/x',
        'javascript:alert(1)',
        'market://details?id=x',
        'https://',
      ]) {
        expect(
          parseAppStatus({
            'update': {'storeUrl': url},
          }).storeUrl,
          isNull,
          reason: url,
        );
      }
    });
  });

  group('AppStatusApiDataSource (PROPOSED)', () {
    test('with proposed_api_v1 off it sends nothing', () async {
      var calls = 0;
      final source = AppStatusApiDataSource(
        client: MockClient((_) async {
          calls++;
          return http.Response('{}', 200);
        }),
        baseUrl: 'https://api.example.test/api/v1',
        build: build,
        flags: const FeatureFlags(),
      );
      expect(await source.getStatus(), isNull);
      expect(calls, 0);
    });

    test('with the flag on it asks for this platform and version, without '
        'a token', () async {
      late http.Request sent;
      final source = AppStatusApiDataSource(
        client: MockClient((r) async {
          sent = r;
          return http.Response(
            jsonEncode({
              'update': {'latestVersion': '1.4.0'},
            }),
            200,
          );
        }),
        baseUrl: 'https://api.example.test/api/v1',
        build: build,
        flags: const FeatureFlags(proposedApiV1: true),
      );
      final status = await source.getStatus();
      expect(status!.latestVersion, const AppVersion(1, 4));
      expect(sent.method, 'GET');
      expect(sent.url.path, '/api/v1/app/status');
      expect(sent.url.queryParameters, {
        'platform': 'android',
        'version': '1.3.0',
        'build': '7',
      });
      expect(sent.headers.containsKey('Authorization'), isFalse);
    });

    test('an error answer throws, so the gate fails open', () async {
      final source = AppStatusApiDataSource(
        client: MockClient((_) async => http.Response('', 500)),
        baseUrl: 'https://api.example.test/api/v1',
        build: build,
        flags: const FeatureFlags(proposedApiV1: true),
      );
      expect(source.getStatus(), throwsA(anything));
    });
  });

  group('AppGateHttpClient', () {
    Future<(http.Response, List<AppGateSignal>, http.BaseRequest)> send(
      int status,
      String body,
    ) async {
      final signals = AppGateSignals();
      final seen = <AppGateSignal>[];
      final sub = signals.stream.listen(seen.add);
      late http.BaseRequest sent;
      final client = AppGateHttpClient(
        inner: MockClient((r) async {
          sent = r;
          return http.Response(body, status);
        }),
        build: build,
        signals: signals,
      );
      final response = await client.get(Uri.parse('https://x.test/a'));
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      return (response, seen, sent);
    }

    test('sends the app version and platform with every request', () async {
      final (_, _, sent) = await send(200, '{}');
      expect(sent.headers['X-Usayd-App-Version'], '1.3.0+7');
      expect(sent.headers['X-Usayd-Platform'], 'android');
    });

    test('426 APP_UPDATE_REQUIRED and 503 MAINTENANCE are signalled, and '
        'the body is passed on unchanged', () async {
      const update = '{"code":"APP_UPDATE_REQUIRED","status":426}';
      final (r1, s1, _) = await send(426, update);
      expect(s1, [AppGateSignal.updateRequired]);
      expect(r1.body, update);

      const down = '{"code":"MAINTENANCE","status":503}';
      final (r2, s2, _) = await send(503, down);
      expect(s2, [AppGateSignal.maintenance]);
      expect(r2.body, down);
    });

    test('other answers are not signals', () async {
      expect((await send(503, '{"code":"OVERLOADED"}')).$2, isEmpty);
      expect((await send(503, '<html>busy</html>')).$2, isEmpty);
      expect((await send(426, '')).$2, isEmpty);
      expect((await send(500, '{"code":"MAINTENANCE"}')).$2, isEmpty);
    });
  });

  group('storePage', () {
    test('the dashboard link first, then Google Play, none on iOS', () {
      expect(
        storePage('https://apps.apple.com/app/id1', build).toString(),
        'https://apps.apple.com/app/id1',
      );
      expect(
        storePage(null, build).toString(),
        'https://play.google.com/store/apps/details?id=academy.usayd.learner',
      );
      const ios = AppBuildInfo(version: '1.3.0', platform: 'ios');
      expect(storePage(null, ios), isNull);
      expect(storePage('http://insecure.test', ios), isNull);
    });
  });
}

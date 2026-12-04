import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:usayd_flutter/core/connection/platform_network.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dev.fluttercommunity.plus/connectivity');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('PlatformNetworkInterfaces', () {
    Future<bool> hasNetwork(Object? Function() answer) {
      messenger.setMockMethodCallHandler(channel, (_) async => answer());
      return PlatformNetworkInterfaces().hasNetwork();
    }

    test('Wi-Fi, mobile data or ethernet count as a network', () async {
      expect(await hasNetwork(() => ['wifi']), isTrue);
      expect(await hasNetwork(() => ['mobile', 'vpn']), isTrue);
      expect(await hasNetwork(() => ['ethernet']), isTrue);
    });

    test('“none” is no network', () async {
      expect(await hasNetwork(() => ['none']), isFalse);
    });

    test('a platform error never claims offline', () async {
      expect(
        await hasNetwork(() => throw PlatformException(code: 'x')),
        isTrue,
      );
    });
  });

  group('HttpServerReachability', () {
    Future<bool> reach(MockClientHandler handler, {Duration? timeout}) =>
        HttpServerReachability(
          'https://api.example.test/api/v1',
          client: MockClient(handler),
          timeout: timeout ?? const Duration(seconds: 6),
        ).canReach();

    test('sends one bare HEAD to the base URL', () async {
      late http.BaseRequest sent;
      await reach((request) async {
        sent = request;
        return http.Response('', 200);
      });
      expect(sent.method, 'HEAD');
      expect(sent.url.toString(), 'https://api.example.test/api/v1');
      expect(
        sent.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')),
      );
    });

    test('any HTTP answer, even an error status, is reachable', () async {
      for (final code in [200, 401, 404, 405, 500, 503]) {
        expect(
          await reach((_) async => http.Response('', code)),
          isTrue,
          reason: '$code',
        );
      }
    });

    test('a transport failure or a timeout is unreachable', () async {
      expect(
        await reach((_) => throw const SocketException('Failed host lookup')),
        isFalse,
      );
      expect(await reach((_) => throw http.ClientException('reset')), isFalse);
      expect(
        await reach(
          (_) => Completer<http.Response>().future,
          timeout: const Duration(milliseconds: 10),
        ),
        isFalse,
      );
    });
  });
}

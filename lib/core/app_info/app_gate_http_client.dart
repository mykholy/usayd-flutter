import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_build_info.dart';
import 'app_gate_signals.dart';

/// Wraps the API's HTTP client (USYD-755):
///
/// - sends `X-Usayd-App-Version` and `X-Usayd-Platform` with every request,
///   so the server can enforce the minimum version;
/// - reports `426 APP_UPDATE_REQUIRED` and `503 MAINTENANCE` answers to
///   [signals], so the gate closes at once instead of each screen failing.
///
/// The response itself is passed on unchanged.
class AppGateHttpClient extends http.BaseClient {
  AppGateHttpClient({
    required http.Client inner,
    required this.build,
    required this.signals,
  }) : _inner = inner;

  final http.Client _inner;
  final AppBuildInfo build;
  final AppGateSignals signals;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    request.headers
      ..['X-Usayd-App-Version'] = build.fullVersion
      ..['X-Usayd-Platform'] = build.platform;
    final response = await _inner.send(request);
    final expected = switch (response.statusCode) {
      426 => ('APP_UPDATE_REQUIRED', AppGateSignal.updateRequired),
      503 => ('MAINTENANCE', AppGateSignal.maintenance),
      _ => null,
    };
    if (expected == null) return response;
    final bytes = await response.stream.toBytes();
    if (_code(bytes) == expected.$1) signals.add(expected.$2);
    return http.StreamedResponse(
      Stream.value(bytes),
      response.statusCode,
      contentLength: bytes.length,
      request: response.request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  static String? _code(List<int> body) {
    try {
      final json = jsonDecode(utf8.decode(body));
      return json is Map ? json['code'] as String? : null;
    } catch (_) {
      return null;
    }
  }

  @override
  void close() => _inner.close();
}

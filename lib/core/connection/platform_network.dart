import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

import 'network_signals.dart';

/// [NetworkInterfaces] from the operating system (`connectivity_plus`).
///
/// When the platform cannot answer, the device counts as connected: the app
/// never says “offline” without evidence.
class PlatformNetworkInterfaces implements NetworkInterfaces {
  PlatformNetworkInterfaces([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static bool _up(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Future<bool> hasNetwork() async {
    try {
      return _up(await _connectivity.checkConnectivity());
    } catch (_) {
      return true;
    }
  }

  @override
  Stream<bool> get changes =>
      _connectivity.onConnectivityChanged.map(_up).handleError((Object _) {});
}

/// [ServerReachability] by one `HEAD` request to the API base URL.
///
/// Any HTTP answer, even an error status, proves the server can be reached.
/// Only a transport failure (no route, DNS, TLS, timeout) counts as
/// unreachable. The request carries no credentials and no personal data,
/// and it calls no API operation.
class HttpServerReachability implements ServerReachability {
  HttpServerReachability(
    this.baseUrl, {
    http.Client? client,
    this.timeout = const Duration(seconds: 6),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  @override
  Future<bool> canReach() async {
    try {
      await _client.head(Uri.parse(baseUrl)).timeout(timeout);
      return true;
    } catch (_) {
      return false;
    }
  }
}

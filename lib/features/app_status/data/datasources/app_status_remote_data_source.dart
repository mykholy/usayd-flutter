import 'package:http/http.dart' as http;

import '../../../../core/app_info/app_build_info.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/contracts/api_contract.dart';
import '../../../../core/network/api_endpoint_resolver.dart';
import '../../../../core/network/api_response_decoder.dart';
import '../../domain/entities/app_status.dart';
import '../../domain/entities/app_version.dart';

/// Reads the app status (USYD-752).
abstract interface class AppStatusRemoteDataSource {
  /// Null when there is no status to read (proposed API off).
  @ProposedApi('USYD-752', 'get__api_v1_app_status')
  Future<AppStatus?> getStatus();
}

/// `GET /api/v1/app/status`: PROPOSED, not in the approved contract.
///
/// With `proposed_api_v1` off (production today) it sends nothing and
/// returns null: the gate stays open, so nobody is blocked. The endpoint is public:
/// no token is sent.
class AppStatusApiDataSource implements AppStatusRemoteDataSource {
  const AppStatusApiDataSource({
    required this.client,
    required this.baseUrl,
    required this.build,
    required this.flags,
    this.timeout = const Duration(seconds: 5),
  });

  final http.Client client;
  final String baseUrl;
  final AppBuildInfo build;
  final FeatureFlags flags;
  final Duration timeout;

  @override
  Future<AppStatus?> getStatus() async {
    if (!flags.proposedApiV1) return null;
    final uri = ApiEndpointResolver(baseUrl)
        .resolve('/api/v1/app/status')
        .replace(
          queryParameters: {
            'platform': build.platform,
            'version': build.version,
            if (build.buildNumber.isNotEmpty) 'build': build.buildNumber,
          },
        );
    final response = await client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(timeout);
    return parseAppStatus(const ApiResponseDecoder().decode(response));
  }
}

/// Lenient reader for the USYD-752 payload (bare or under `data`). A field
/// of the wrong type is ignored, never fatal, so a bad value cannot lock
/// users out by crashing the check.
AppStatus parseAppStatus(Map<String, dynamic> json) {
  final body = json['data'] is Map<String, dynamic>
      ? json['data'] as Map<String, dynamic>
      : json;
  final maintenance = _map(body['maintenance']);
  final update = _map(body['update']);
  return AppStatus(
    maintenance: maintenance['active'] == true,
    maintenanceMessage: _text(maintenance['message']),
    maintenanceEndsAt: switch (maintenance['endsAt']) {
      final String s => DateTime.tryParse(s),
      _ => null,
    },
    minimumVersion: _version(update['minimumVersion']),
    latestVersion: _version(update['latestVersion']),
    storeUrl: _httpsUrl(update['storeUrl']),
    releaseNotes: _text(update['releaseNotes']),
  );
}

Map<String, dynamic> _map(Object? v) =>
    v is Map<String, dynamic> ? v : const {};

AppVersion? _version(Object? v) => v is String ? AppVersion.tryParse(v) : null;

/// Only `https` store links are ever opened.
String? _httpsUrl(Object? v) {
  final uri = v is String ? Uri.tryParse(v) : null;
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
      ? v as String
      : null;
}

LocalizedText? _text(Object? v) {
  if (v is! Map) return null;
  String? s(Object? x) => x is String && x.trim().isNotEmpty ? x.trim() : null;
  final ar = s(v['ar']);
  final en = s(v['en']);
  if (ar == null && en == null) return null;
  return LocalizedText(ar: ar ?? en!, en: en ?? ar!);
}

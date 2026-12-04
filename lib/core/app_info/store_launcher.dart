import 'package:url_launcher/url_launcher.dart';

import 'app_build_info.dart';

/// Opens this app's store page (USYD-755).
abstract interface class StoreLauncher {
  /// False when nothing could open the link.
  Future<bool> open(Uri uri);
}

/// The store app or the browser, outside the app.
class UrlStoreLauncher implements StoreLauncher {
  const UrlStoreLauncher();

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

/// The store page: the dashboard's `https` link, else the Google Play page
/// for this application id. iOS has no fallback: an App Store link needs
/// the app's numeric id, which only the dashboard knows.
Uri? storePage(String? storeUrl, AppBuildInfo build) {
  final configured = storeUrl == null ? null : Uri.tryParse(storeUrl);
  if (configured != null &&
      configured.scheme == 'https' &&
      configured.host.isNotEmpty) {
    return configured;
  }
  if (build.platform == 'android' && build.packageName.isNotEmpty) {
    return Uri.https('play.google.com', '/store/apps/details', {
      'id': build.packageName,
    });
  }
  return null;
}

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// This build's version and platform, read once at start-up (USYD-755).
/// Sent with every API request and compared by the app status gate.
class AppBuildInfo {
  const AppBuildInfo({
    required this.version,
    this.buildNumber = '',
    required this.platform,
    this.packageName = '',
  });

  /// Tests and builds that could not read the platform: version 0.0.0
  /// never forces an update on its own (the status sets the minimum).
  static const unknown = AppBuildInfo(version: '0.0.0', platform: 'unknown');

  /// `major.minor.patch` from the store build (`pubspec.yaml` version).
  final String version;
  final String buildNumber;

  /// `android`, `ios`, or the platform's name elsewhere.
  final String platform;

  /// Android application id / iOS bundle id.
  final String packageName;

  /// `1.4.0+42` (the `X-Usayd-App-Version` header).
  String get fullVersion =>
      buildNumber.isEmpty ? version : '$version+$buildNumber';

  static Future<AppBuildInfo> load() async {
    final platform = defaultTargetPlatform.name.toLowerCase();
    try {
      final info = await PackageInfo.fromPlatform();
      return AppBuildInfo(
        version: info.version,
        buildNumber: info.buildNumber,
        platform: platform,
        packageName: info.packageName,
      );
    } catch (_) {
      return AppBuildInfo(version: unknown.version, platform: platform);
    }
  }
}

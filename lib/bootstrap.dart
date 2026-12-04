import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;

import 'core/app_info/app_build_info.dart';
import 'core/base/dependency_injection.dart';
import 'core/base/main_app.dart';
import 'core/base/production_data_sources.dart';
import 'core/config/environment.dart';
import 'core/config/flavor_config.dart';
import 'core/constants/image_credits.dart';
import 'core/telemetry/telemetry.dart';
import 'core/telemetry/telemetry_setup.dart';

Future<void> bootstrap({
  AppFlavor? requested,
  DataSourceRegistrar dataSources = registerProductionDataSources,
  bool showSampleMarkers = false,
  Widget Function(BuildContext context, Widget child)? overlayBuilder,
  Listenable? reload,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerImageCredits();
  final flavor = resolveEnvironment(
    nativeFlavor: appFlavor,
    requested: requested,
    release: kReleaseMode,
  );
  configureEnvironment(
    flavor,
    platform: defaultTargetPlatform,
    devApiBaseUrl: const String.fromEnvironment('DEV_API_BASE_URL'),
  );
  await initializeTelemetry();
  routeUncaughtErrorsToTelemetry();
  // Startup after Firebase is ready until the first frame is on screen.
  final firstFrame = Telemetry.startTrace('flutter_first_frame');
  tzdata.initializeTimeZones();
  await configureDependencies(dataSources, build: await AppBuildInfo.load());
  runApp(
    UsaydApp(
      showSampleMarkers: showSampleMarkers,
      overlayBuilder: overlayBuilder,
      reload: reload,
    ),
  );
  unawaited(
    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
      (_) => firstFrame.stop(),
    ),
  );
}

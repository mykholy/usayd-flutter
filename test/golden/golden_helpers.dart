import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';

/// Real-font golden helpers.
///
/// Text renders with the bundled fonts (Amiri, Readex Pro, Lucide icons…),
/// so the images show the real design — and real glyph metrics catch font
/// overflows. Real-font rasterisation differs per OS, so baselines live in
/// `goldens/<os>/`. On an OS without a baseline (e.g. Linux CI before one
/// is recorded) the screen is still rendered with real fonts and must not
/// throw or overflow; only the pixel comparison is skipped.
///
/// Record / refresh: `flutter test --tags golden --update-goldens`.
abstract final class Goldens {
  static bool _fontsLoaded = false;

  /// Loads every family from the app's FontManifest (once per isolate).
  static Future<void> loadAppFonts() async {
    if (_fontsLoaded) return;
    final manifest =
        json.decode(await rootBundle.loadString('FontManifest.json'))
            as List<dynamic>;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(entry['family'] as String);
      for (final font in (entry['fonts'] as List).cast<Map>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    _fontsLoaded = true;
  }

  /// Full-page phone surface: 390 pt wide, [height] pt tall, at 1.5×.
  static void setPage(WidgetTester tester, double height) {
    tester.view.physicalSize = Size(390 * _dpr, height * _dpr);
    tester.view.devicePixelRatio = _dpr;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  static const double _dpr = 1.5;

  /// Lets asset images and SVGs finish decoding (real async), then settles.
  static Future<void> settleImages(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pumpAndSettle();
    }
  }

  /// Navigates with the app router.
  static Future<void> go(WidgetTester tester, String location) async {
    final ctx = tester.element(find.byType(UsaydMobileScaffold).first);
    GoRouter.of(ctx).go(location);
    await tester.pumpAndSettle();
  }

  static String _path(String name) =>
      'goldens/${Platform.operatingSystem}/$name.png';

  /// Compares the whole app against `goldens/<os>/<name>.png`, or — when
  /// this OS has no baseline and we are not updating — only asserts that
  /// the real-font render produced no exception.
  static Future<void> expectScreen(WidgetTester tester, String name) async {
    await settleImages(tester);
    expect(tester.takeException(), isNull, reason: name);
    final path = _path(name);
    final hasBaseline = File('test/golden/$path').existsSync();
    if (!hasBaseline && !autoUpdateGoldenFiles) {
      // ignore: avoid_print
      print(
        'golden "$name": no ${Platform.operatingSystem} baseline; '
        'rendered with real fonts, comparison skipped.',
      );
      return;
    }
    await expectLater(find.byType(MaterialApp).first, matchesGoldenFile(path));
  }
}

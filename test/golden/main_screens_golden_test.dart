@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../helpers/test_harness.dart';
import 'golden_helpers.dart';

/// Real-font goldens of the main screens (see `golden_helpers.dart`).
/// Sample data, fixed clock (5 min before the sample lesson), reduced motion.
void main() {
  setUpAll(Goldens.loadAppFonts);

  group('Login & phone field', () {
    Future<void> login(WidgetTester tester, AppLocale locale) async {
      await TestHarness.pumpApp(tester, role: null, locale: locale);
      Goldens.setPage(tester, 1100);
      await tester.pumpAndSettle();
    }

    testWidgets('login · ar · light', (tester) async {
      await login(tester, AppLocale.ar);
      await Goldens.expectScreen(tester, 'login_ar_light');
    });
    testWidgets('login · en · light', (tester) async {
      await login(tester, AppLocale.en);
      await Goldens.expectScreen(tester, 'login_en_light');
    });

    for (final locale in [AppLocale.ar, AppLocale.en]) {
      testWidgets('country picker · ${locale.name}', (tester) async {
        await TestHarness.pumpApp(tester, role: null, locale: locale);
        Goldens.setPage(tester, 844);
        await tester.pumpAndSettle();
        await tester.tap(find.text('+966'));
        await tester.pumpAndSettle();
        await Goldens.expectScreen(tester, 'phone_picker_${locale.name}');
      });
    }
  });
}

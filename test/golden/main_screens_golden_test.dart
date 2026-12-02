@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';

import '../helpers/test_harness.dart';
import 'golden_helpers.dart';

/// Real-font goldens of the main screens (see `golden_helpers.dart`).
/// Sample data, fixed clock (5 min before the sample lesson), reduced motion.
void main() {
  setUpAll(Goldens.loadAppFonts);

  Future<void> home(
    WidgetTester tester, {
    InterfaceMode mode = InterfaceMode.pro,
    AppLocale locale = AppLocale.ar,
    ThemeMode theme = ThemeMode.light,
    double height = 2900,
  }) async {
    await TestHarness.pumpApp(
      tester,
      mode: mode,
      locale: locale,
      themeMode: theme,
    );
    Goldens.setPage(tester, height);
    await tester.pumpAndSettle();
  }

  group('Youth (Pro) home', () {
    testWidgets('ar · light', (tester) async {
      await home(tester);
      await Goldens.expectScreen(tester, 'home_pro_ar_light');
    });
    testWidgets('ar · dark', (tester) async {
      await home(tester, theme: ThemeMode.dark);
      await Goldens.expectScreen(tester, 'home_pro_ar_dark');
    });
    testWidgets('en · light', (tester) async {
      await home(tester, locale: AppLocale.en);
      await Goldens.expectScreen(tester, 'home_pro_en_light');
    });
  });

  group('Kids', () {
    testWidgets('home · ar · light', (tester) async {
      await home(tester, mode: InterfaceMode.kids, height: 1700);
      await Goldens.expectScreen(tester, 'home_kids_ar_light');
    });
    testWidgets('path · ar · light', (tester) async {
      await home(tester, mode: InterfaceMode.kids, height: 1900);
      await Goldens.go(tester, AppRoute.kidsPath);
      await Goldens.expectScreen(tester, 'kids_path_ar_light');
    });
  });

  group('Teacher profile', () {
    Future<void> profile(
      WidgetTester tester, {
      AppLocale locale = AppLocale.ar,
      ThemeMode theme = ThemeMode.light,
    }) async {
      await home(tester, locale: locale, theme: theme);
      final label = locale == AppLocale.ar ? 'عرض الملف' : 'View profile';
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
      Goldens.setPage(tester, 2300);
      await tester.pumpAndSettle();
    }

    testWidgets('ar · light', (tester) async {
      await profile(tester);
      await Goldens.expectScreen(tester, 'teacher_profile_ar_light');
    });
    testWidgets('en · dark', (tester) async {
      await profile(tester, locale: AppLocale.en, theme: ThemeMode.dark);
      await Goldens.expectScreen(tester, 'teacher_profile_en_dark');
    });
  });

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

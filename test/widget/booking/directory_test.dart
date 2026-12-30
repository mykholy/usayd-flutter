import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/features/booking/presentation/booking_screen.dart';

import '../../helpers/test_harness.dart';

Future<void> _open(WidgetTester tester) async {
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go('/teachers');
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a filter narrows the list and Book opens booking', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _tap(tester, find.byKey(const ValueKey('filter-female')));
    expect(find.byKey(const ValueKey('teacher-card-teacher-1')), findsNothing);
    await _tap(tester, find.byKey(const ValueKey('book-teacher-2')));
    expect(find.byType(BookingScreen), findsOneWidget);
  });

  testWidgets('no match says so', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('No teacher matches'), findsOneWidget);
  });

  testWidgets('with the flag off the list is unchanged', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _open(tester);
    expect(find.text('Search teachers'), findsNothing);
    expect(find.byKey(const ValueKey('book-teacher-1')), findsNothing);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Kids, ${theme.name}, large text on a small phone', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await TestHarness.pumpApp(
        tester,
        mode: InterfaceMode.kids,
        themeMode: theme,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      await _open(tester);
      expect(tester.takeException(), isNull);
    });
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/features/today/presentation/widgets/plan_compare.dart';

import '../../helpers/test_harness.dart';

Future<void> _open(WidgetTester tester) async {
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go('/plans');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('compare shows prices; a question opens', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    expect(find.text('Compare plans'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    final question = find.text('Can I change my plan?');
    await tester.ensureVisible(question);
    await tester.pumpAndSettle();
    await tester.tap(question);
    await tester.pumpAndSettle();
    expect(find.textContaining('approved answer'), findsOneWidget);
  });

  testWidgets('a child sees no price', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      mode: InterfaceMode.kids,
    );
    await _open(tester);
    expect(find.byType(PlanCompare), findsOneWidget);
    expect(find.text('Price'), findsNothing);
  });

  testWidgets('with checkout off there is no comparison', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _open(tester);
    expect(find.byType(PlanCompare), findsNothing);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Arabic, ${theme.name}, large text on a small phone', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await TestHarness.pumpApp(
        tester,
        themeMode: theme,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      await _open(tester);
      expect(tester.takeException(), isNull);
    });
  }
}

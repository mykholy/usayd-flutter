import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';

import '../helpers/test_harness.dart';

BuildContext _ctx(WidgetTester t) =>
    t.element(find.byType(UsaydMobileScaffold).first);

Future<void> _go(WidgetTester tester, String location) async {
  GoRouter.of(_ctx(tester)).go(location);
  await tester.pumpAndSettle();
}

Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

void main() {
  const learnerRoutes = {
    AppRoute.region: 'UX-GLOB-017',
    '/web/booking': 'UX-LEARNER-008',
  };

  for (final locale in AppLocale.values) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'learner (Professional) routes · ${locale.name} · ${theme.name}',
        (tester) async {
          await TestHarness.pumpApp(tester, locale: locale, themeMode: theme);
          for (final e in learnerRoutes.entries) {
            await _go(tester, e.key);
            expect(_screen(e.value), findsOneWidget, reason: e.key);
            expect(tester.takeException(), isNull, reason: e.key);
          }
        },
      );
    }
  }
}

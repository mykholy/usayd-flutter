import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';

import 'schedule_helpers.dart';

final _card = find.byKey(const ValueKey('credits-left'));

Future<void> _toCard(WidgetTester t) async {
  await t.ensureVisible(_card);
  await t.pumpAndSettle();
}

void main() {
  group('credits for an extra lesson', () {
    testWidgets('with credits: the count and the renewal date', (t) async {
      await openSchedule(t);
      await _toCard(t);
      expect(find.text('Lesson credits'), findsOneWidget);
      expect(find.text('3 left'), findsOneWidget);
      expect(find.textContaining('Your plan renews on'), findsOneWidget);
      expect(find.text('Change plan'), findsNothing);
      // Booking is still the Schedule's own button: no payment step.
      expect(find.text('Book a lesson'), findsOneWidget);
    });

    testWidgets('no credits: renewal date and Change plan', (t) async {
      await openSchedule(t, configure: (d) => d.credits = 0);
      await _toCard(t);
      expect(find.text('No credits left'), findsOneWidget);
      expect(find.textContaining('Your plan renews on'), findsOneWidget);
      expect(find.text('Change plan'), findsOneWidget);
    });

    testWidgets('Change plan only when the server allows it', (t) async {
      await openSchedule(
        t,
        configure: (d) => d
          ..credits = 0
          ..canChangePlan = false,
      );
      await _toCard(t);
      expect(find.text('No credits left'), findsOneWidget);
      expect(find.text('Change plan'), findsNothing);
    });

    testWidgets('empty scenario: no credits', (t) async {
      await openSchedule(
        t,
        configure: (_) => sl<FixtureScenario>().value = FixtureState.empty,
      );
      // Empty Schedule has no agenda, so the card is not shown with it.
      expect(find.text('Lesson credits'), findsNothing);
    });

    testWidgets('off with the flag, so Schedule is unchanged', (t) async {
      await openSchedule(t, flag: false);
      expect(_card, findsNothing);
    });

    testWidgets('not on the Past list', (t) async {
      await openSchedule(t);
      await t.tap(find.text('Past'));
      await t.pumpAndSettle();
      expect(_card, findsNothing);
    });

    testWidgets('digits follow the language', (t) async {
      await openSchedule(t, locale: AppLocale.ar);
      await _toCard(t);
      expect(find.text('المتبقي ٣'), findsOneWidget);
    });

    testWidgets('large text does not overflow', (t) async {
      await openSchedule(t);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await _toCard(t);
      expect(t.takeException(), isNull);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_lesson_change_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';

import 'schedule_helpers.dart';

Finder get _slot => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('slot-'),
);

/// Opens the teacher-missed lesson in Past and its “Book a makeup lesson”.
Future<FixtureLessonChangeDataSource> _openOffer(
  WidgetTester t, {
  AppLocale locale = AppLocale.en,
  String past = 'Past',
  String manage = 'Manage lesson',
}) async {
  final data = await openSchedule(t, locale: locale);
  await t.tap(find.text(past));
  await t.pumpAndSettle();
  await openManage(t, label: manage);
  await t.tap(find.byKey(const ValueKey('manage-makeup')));
  await t.pumpAndSettle();
  return data;
}

Future<void> _press(WidgetTester t, String label) async {
  await t.ensureVisible(find.text(label));
  await t.pumpAndSettle();
  await t.tap(find.text(label));
  await t.pumpAndSettle();
}

Future<void> _pick(WidgetTester t) async {
  await t.ensureVisible(_slot.first);
  await t.pumpAndSettle();
  await t.tap(_slot.first);
  await t.pumpAndSettle();
}

void main() {
  group('the teacher-missed lesson', () {
    testWidgets('shows what happened and the makeup offer', (t) async {
      await openSchedule(t);
      await t.tap(find.text('Past'));
      await t.pumpAndSettle();
      // Only the cancelled lesson can carry an offer, not the completed one.
      expect(find.text('Manage lesson'), findsOneWidget);
      await openManage(t);
      expect(
        find.text('The teacher could not attend. Your credit was returned.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('manage-makeup')), findsOneWidget);
      expect(find.byKey(const ValueKey('manage-cancel')), findsNothing);
      expect(find.byKey(const ValueKey('manage-move')), findsNothing);
    });
  });

  group('makeup lesson', () {
    testWidgets('book a time with the returned credit', (t) async {
      final data = await _openOffer(t);
      expect(find.text('Book a makeup lesson'), findsWidgets);
      expect(find.textContaining('This offer ends'), findsOneWidget);
      expect(find.text('Book this time'), findsNothing);
      await _pick(t);
      await _press(t, 'Book this time');
      expect(find.textContaining('Makeup lesson booked for'), findsOneWidget);
      expect(data.changes.bookedOffers, hasLength(1));
    });

    testWidgets('keep the credit: no lesson is booked', (t) async {
      final data = await _openOffer(t);
      await _press(t, 'Keep the credit');
      expect(find.text('The credit stays in your wallet.'), findsOneWidget);
      expect(data.changes.bookedOffers, isEmpty);
      expect(data.changes.keptOffers, {'m1'});
    });

    testWidgets('once kept, the offer is gone', (t) async {
      await _openOffer(t);
      await _press(t, 'Keep the credit');
      await _press(t, 'Close');
      await openManage(t);
      expect(find.byKey(const ValueKey('manage-makeup')), findsNothing);
    });

    testWidgets('an offer that ran out says so', (t) async {
      final data = await openSchedule(t);
      data.offerExpired = true;
      await t.tap(find.text('Past'));
      await t.pumpAndSettle();
      await openManage(t);
      await t.tap(find.byKey(const ValueKey('manage-makeup')));
      await t.pumpAndSettle();
      expect(
        find.text('This offer has ended. Your credit stays in your wallet.'),
        findsOneWidget,
      );
      expect(data.changes.bookedOffers, isEmpty);
    });

    testWidgets('a time taken meanwhile is reloaded and marked', (t) async {
      final data = await _openOffer(t);
      await _pick(t);
      final key = _slot.first.evaluate().single.widget.key!;
      data.takenSlots.add(
        DateTime.parse('${(key as ValueKey).value}'.substring(5)),
      );
      await _press(t, 'Book this time');
      expect(
        find.text('That time was just taken. Choose another.'),
        findsOneWidget,
      );
      expect(find.byKey(key), findsNothing);
      expect(data.changes.bookedOffers, isEmpty);
    });

    testWidgets('a failure changes nothing and can be retried', (t) async {
      final data = await _openOffer(t);
      await _pick(t);
      sl<FixtureScenario>().value = FixtureState.offline;
      await _press(t, 'Book this time');
      expect(
        find.text("We couldn't complete that. Nothing changed."),
        findsOneWidget,
      );
      expect(data.changes.bookedOffers, isEmpty);
      sl<FixtureScenario>().value = FixtureState.data;
      await _press(t, 'Retry');
      await _press(t, 'Book this time');
      expect(data.changes.bookedOffers, hasLength(1));
    });
  });

  group('layout', () {
    testWidgets('large text does not overflow', (t) async {
      await openSchedule(t);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await t.tap(find.text('Past'));
      await t.pumpAndSettle();
      await openManage(t);
      // At this size the sheet scrolls.
      await t.ensureVisible(find.byKey(const ValueKey('manage-makeup')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('manage-makeup')));
      await t.pumpAndSettle();
      await _pick(t);
      expect(t.takeException(), isNull);
    });

    testWidgets('Arabic reads right to left', (t) async {
      await _openOffer(
        t,
        locale: AppLocale.ar,
        past: 'السابقة',
        manage: 'إدارة الحصة',
      );
      expect(find.text('حجز حصة تعويضية'), findsWidgets);
      expect(t.takeException(), isNull);
    });
  });
}

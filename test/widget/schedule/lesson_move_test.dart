import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/lesson_change_entities.dart';

import 'schedule_helpers.dart';

Finder get _slot => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('slot-'),
);

Future<void> _startMove(
  WidgetTester t, {
  bool last = false,
  String label = 'Manage lesson',
  String move = 'manage-move',
}) async {
  await openManage(t, last: last, label: label);
  await t.tap(find.byKey(ValueKey(move)));
  await t.pumpAndSettle();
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
  group('free move', () {
    testWidgets('moves at once and the credit is not touched', (t) async {
      final data = await openSchedule(t);
      await _startMove(t, last: true);
      expect(find.text('Change the time'), findsWidgets);
      expect(find.textContaining('Times in your time zone'), findsOneWidget);
      expect(find.text('Confirm the new time'), findsNothing);
      await _pick(t);
      expect(find.textContaining("Teacher's time:"), findsOneWidget);
      await _press(t, 'Confirm the new time');
      expect(find.textContaining('Your lesson moved to'), findsOneWidget);
      expect(data.changes.moved, hasLength(1));
      expect(data.changes.requests, isEmpty);
    });
  });

  group('needs the teacher', () {
    testWidgets('a request is sent and the lesson stays', (t) async {
      final data = await openSchedule(t);
      await _startMove(t);
      await _pick(t);
      await _press(t, 'Send the request to the teacher');
      expect(
        find.text(
          'Request sent. Your lesson stays as it is until the teacher answers.',
        ),
        findsOneWidget,
      );
      expect(data.changes.moved, isEmpty);
      expect(data.changes.requests, hasLength(1));
    });

    testWidgets('a pending request is shown and blocks a second one', (
      t,
    ) async {
      final data = await openSchedule(t);
      await _startMove(t);
      await _pick(t);
      await _press(t, 'Send the request to the teacher');
      await _press(t, 'Close');
      expect(data.changes.requests, hasLength(1));
      await openManage(t);
      expect(
        find.textContaining('Waiting for the teacher to answer'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('manage-move')), findsNothing);
      expect(find.byKey(const ValueKey('manage-cancel')), findsOneWidget);
    });

    for (final (status, text) in [
      (RescheduleRequestStatus.approved, 'The teacher approved the new time.'),
      (
        RescheduleRequestStatus.declined,
        "The teacher couldn't make that time. Your lesson stays as it is.",
      ),
      (
        RescheduleRequestStatus.expired,
        'The request expired. Your lesson stays as it is.',
      ),
    ]) {
      testWidgets('a $status request says so', (t) async {
        final data = await openSchedule(t);
        await data.reschedule(
          bookingId: 'b1',
          newStartUtc: DateTime.utc(2026, 12, 10, 13),
          idempotencyKey: 'k',
        );
        data.requestStatus = status;
        await openManage(t);
        expect(find.text(text), findsOneWidget);
        expect(
          find.textContaining('Times the teacher suggests'),
          status == RescheduleRequestStatus.declined
              ? findsOneWidget
              : findsNothing,
        );
      });
    }
  });

  group('when something goes wrong', () {
    testWidgets('a time taken meanwhile is reloaded and marked', (t) async {
      final data = await openSchedule(t);
      await _startMove(t, last: true);
      await _pick(t);
      final key = _slot.first.evaluate().single.widget.key!;
      data.takenSlots.addAll({
        for (final e in _slot.evaluate())
          if (e.widget.key == key)
            DateTime.parse('${(key as ValueKey).value}'.substring(5)),
      });
      await _press(t, 'Confirm the new time');
      expect(
        find.text('That time was just taken. Choose another.'),
        findsOneWidget,
      );
      expect(find.byKey(key), findsNothing);
      expect(data.changes.moved, isEmpty);
    });

    testWidgets('no free time says so', (t) async {
      final data = await openSchedule(t);
      final now = sl<Clock>().nowUtc();
      final day = DateTime.utc(now.year, now.month, now.day);
      for (var d = 0; d <= 40; d++) {
        for (final h in const [13, 14, 16, 17]) {
          data.takenSlots.add(day.add(Duration(days: d, hours: h)));
        }
      }
      await _startMove(t, last: true);
      expect(
        find.text('The teacher has no free times right now.'),
        findsOneWidget,
      );
      expect(_slot, findsNothing);
    });

    testWidgets('a failure leaves the lesson and can be retried', (t) async {
      final data = await openSchedule(t);
      await _startMove(t, last: true);
      await _pick(t);
      sl<FixtureScenario>().value = FixtureState.offline;
      await _press(t, 'Confirm the new time');
      expect(
        find.text("We couldn't change the time. Your lesson is unchanged."),
        findsOneWidget,
      );
      expect(data.changes.moved, isEmpty);
      sl<FixtureScenario>().value = FixtureState.data;
      await _press(t, 'Retry');
      await _press(t, 'Confirm the new time');
      expect(data.changes.moved, hasLength(1));
    });
  });

  group('layout', () {
    testWidgets('large text does not overflow', (t) async {
      await openSchedule(t);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await _startMove(t, last: true);
      await _pick(t);
      expect(t.takeException(), isNull);
    });

    testWidgets('Arabic reads right to left', (t) async {
      await openSchedule(t, locale: AppLocale.ar);
      await _startMove(t, last: true, label: 'إدارة الحصة');
      expect(find.text('تغيير الموعد'), findsWidgets);
      expect(find.textContaining('المواعيد بتوقيتك'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}

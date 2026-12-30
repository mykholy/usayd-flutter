import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_booking_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:usayd_flutter/features/booking/presentation/booking_screen.dart';
import 'package:usayd_flutter/shared/widgets/choice_pill.dart';

import '../../helpers/test_harness.dart';

FixtureBookingDataSource get _server =>
    sl<BookingRemoteDataSource>() as FixtureBookingDataSource;

Future<void> _open(WidgetTester tester) async {
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go('/book/teacher-1');
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The third day ahead, so no sample slot is already in the past.
Future<void> _pickSlot(WidgetTester tester) async {
  final days = find.byWidgetPredicate(
    (w) => w is ChoicePill && '${w.key}'.contains('book-day-'),
  );
  await _tap(tester, days.at(2));
  await _tap(tester, _slots.first);
}

final _slots = find.byWidgetPredicate(
  (w) => w is ChoicePill && '${w.key}'.contains('book-slot-'),
);

void main() {
  testWidgets('type, time, review, book, then the calendar', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    expect(find.text('3 lesson credits left'), findsOneWidget);
    await _pickSlot(tester);
    await _tap(tester, find.text('Review'));
    expect(find.text('Check your booking'), findsOneWidget);
    expect(find.textContaining('cancel a day before'), findsOneWidget);
    expect(_server.keys, isEmpty);
    await _tap(tester, find.text('Confirm booking'));
    expect(find.text('Your lesson is booked'), findsOneWidget);
    expect(find.text('2 lesson credits left'), findsOneWidget);
    expect(_server.keys, hasLength(1));
    await _tap(tester, find.text('Add to calendar'));
    expect(find.textContaining('calendar'), findsWidgets);
  });

  testWidgets('a full slot cannot be chosen', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _pickSlot(tester);
    expect(tester.widgetList<ChoicePill>(_slots).elementAt(1).onTap, isNull);
  });

  testWidgets('a slot taken at confirm goes back to the times', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _pickSlot(tester);
    final key = tester.widgetList<ChoicePill>(_slots).first.key!;
    final at = DateTime.parse(
      (key as ValueKey<String>).value.replaceFirst('book-slot-', ''),
    );
    await _tap(tester, find.text('Review'));
    _server.takenSlots.add(at);
    await _tap(tester, find.text('Confirm booking'));
    expect(
      find.text('That time was just taken. Choose another.'),
      findsOneWidget,
    );
    expect(tester.widgetList<ChoicePill>(_slots).first.onTap, isNull);
  });

  testWidgets('a retry reuses the key', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _pickSlot(tester);
    await _tap(tester, find.text('Review'));
    sl<FixtureScenario>().value = FixtureState.offline;
    await _tap(tester, find.text('Confirm booking'));
    await _tap(tester, find.text('Confirm booking'));
    expect(_server.keys, hasLength(2));
    expect(_server.keys.toSet(), hasLength(1));
    expect(find.text('We could not book it. Try again.'), findsOneWidget);
  });

  for (final kids in [false, true]) {
    testWidgets('no credits: ${kids ? 'a child' : 'an adult'}', (tester) async {
      await TestHarness.pumpApp(
        tester,
        locale: AppLocale.en,
        mode: kids ? InterfaceMode.kids : InterfaceMode.pro,
      );
      _server.credits = 0;
      await _open(tester);
      await _pickSlot(tester);
      await _tap(tester, find.text('Review'));
      expect(find.text('Check your booking'), findsNothing);
      expect(find.text('See plans'), kids ? findsNothing : findsOneWidget);
      expect(
        find.text('Ask your guardian to add lessons.'),
        kids ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('with the flag off there is no native booking', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _open(tester);
    expect(find.byType(BookingScreen), findsNothing);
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
      await _pickSlot(tester);
      expect(tester.takeException(), isNull);
      await _tap(tester, find.text('مراجعة'));
      expect(tester.takeException(), isNull);
      await _tap(tester, find.text('تأكيد الحجز'));
      expect(tester.takeException(), isNull);
    });
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_consultation_data_source.dart';
import 'package:usayd_flutter/features/consultation/data/datasources/consultation_remote_data_source.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';

import '../../helpers/test_harness.dart';

/// USYD-801 · “My consultations”: upcoming and past, and cancelling.

late FixtureConsultationDataSource _data;
final _ids = <String>[];

/// One paid booking per status, made by the sample server itself.
Future<void> _book(List<ConsultationStatus> statuses) async {
  _ids.clear();
  for (var i = 0; i < statuses.length; i++) {
    final day = DateTime.now().toUtc().add(Duration(days: 20 + i));
    final hold = await _data.hold(
      teacherId: 'teacher-1',
      minutes: 30,
      // Half past is never taken in the sample diary.
      startUtc: DateTime.utc(day.year, day.month, day.day, 9, 30),
    );
    final booked = await _data.pay(hold.id);
    _ids.add(booked.id);
    _data.move(booked.id, statuses[i]);
  }
}

Future<void> _open(
  WidgetTester t,
  List<ConsultationStatus> statuses, {
  AppLocale locale = AppLocale.en,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
}) async {
  await TestHarness.pumpApp(t, locale: locale, breakpoint: breakpoint);
  _data = sl<ConsultationRemoteDataSource>() as FixtureConsultationDataSource;
  await _book(statuses);
  GoRouter.of(
    t.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.consultationMine);
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Finder _cancel(int i) => find.byKey(ValueKey('consultation-cancel-${_ids[i]}'));
final _confirm = find.byKey(const ValueKey('consultation-cancel-confirm'));

Future<ConsultationStatus> _status(int i) async =>
    (await _data.mine()).firstWhere((c) => c.id == _ids[i]).status;

void main() {
  testWidgets('upcoming and past follow the server’s status', (t) async {
    await _open(t, [
      ConsultationStatus.awaitingTeacher,
      ConsultationStatus.declined,
    ]);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
    expect(find.text('Declined by the teacher'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Waiting for the teacher')).dy,
      lessThan(t.getTopLeft(find.text('Past')).dy),
    );
    expect(_cancel(0), findsOneWidget);
    expect(_cancel(1), findsNothing);
  });

  testWidgets('cancelling asks first, then moves it to the past', (t) async {
    await _open(t, [ConsultationStatus.confirmed]);
    expect(find.text('Past'), findsNothing);
    await _tap(t, _cancel(0));
    await _tap(t, find.text('Keep it'));
    expect(await _status(0), ConsultationStatus.confirmed);

    await _tap(t, _cancel(0));
    await _tap(t, _confirm);
    expect(await _status(0), ConsultationStatus.cancelled);
    expect(find.text('Upcoming'), findsNothing);
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('a booking that moved on is read again, not cancelled', (
    t,
  ) async {
    await _open(t, [ConsultationStatus.confirmed]);
    await _tap(t, _cancel(0));
    _data.move(_ids[0], ConsultationStatus.completed);
    await _tap(t, _confirm);
    expect(await _status(0), ConsultationStatus.completed);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.textContaining("couldn't cancel"), findsOneWidget);
    await t.pump(const Duration(seconds: 10));
    await t.pumpAndSettle();
  });

  testWidgets('Arabic on a compact phone', (t) async {
    await _open(
      t,
      [ConsultationStatus.confirmed, ConsultationStatus.cancelled],
      locale: AppLocale.ar,
      breakpoint: ScreenBreakpoint.compactPhone,
    );
    expect(find.text('القادمة'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}

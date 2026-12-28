import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_consultation_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/consultation/data/datasources/consultation_remote_data_source.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/consultation_repository.dart';
import 'package:usayd_flutter/features/consultation/presentation/view_models/consultation_mine_view_model.dart';

import '../../helpers/test_harness.dart';

/// USYD-801 · “My consultations”: upcoming and past, and cancelling.

class _Gated implements ConsultationRepository {
  _Gated(this.gate);

  final Future<void> gate;
  var cancels = 0;

  @override
  Future<void> cancel({
    required String consultationId,
    required String idempotencyKey,
  }) {
    cancels++;
    return gate;
  }

  @override
  Future<List<Consultation>> mine() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

  test('a second cancel while one is running says nothing', () async {
    final gate = Completer<void>();
    final repo = _Gated(gate.future);
    final vm = ConsultationMineViewModel(repository: repo);
    final first = vm.cancel('a');
    expect(await vm.cancel('a'), isNull);
    gate.complete();
    expect(await first, isTrue);
    expect(repo.cancels, 1);
  });

  test('a retry after a refusal is refused again, not reported done', () async {
    final data = FixtureConsultationDataSource(
      FixtureScenario(),
      const FixtureTime(SystemClock()),
    );
    _data = data;
    await _book([ConsultationStatus.completed]);
    for (var i = 0; i < 2; i++) {
      await expectLater(
        data.cancel(consultationId: _ids[0], idempotencyKey: 'k'),
        throwsA(isA<Failure>()),
      );
    }
  });

  testWidgets('large text fits', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, [ConsultationStatus.confirmed]);
    expect(_cancel(0), findsOneWidget);
    expect(t.takeException(), isNull);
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

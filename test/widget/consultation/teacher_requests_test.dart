import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_consultation_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_teacher_consultation_data_source.dart';
import 'package:usayd_flutter/features/consultation/data/datasources/consultation_remote_data_source.dart';
import 'package:usayd_flutter/features/consultation/data/datasources/teacher_consultation_remote_data_source.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';

import '../../helpers/test_harness.dart';

/// USYD-801 · the teacher is told of a paid booking and answers it.

late FixtureConsultationDataSource _learner;
late FixtureTeacherConsultationDataSource _teacher;

/// A learner's booking made by the sample server: paid, or only held.
Future<String> _book({bool paid = true}) async {
  final day = DateTime.now().toUtc().add(const Duration(days: 20));
  final hold = await _learner.hold(
    teacherId: 'teacher-1',
    minutes: 30,
    startUtc: DateTime.utc(day.year, day.month, day.day, 9, 30),
    question: paid ? 'paid question' : 'unpaid question',
  );
  return paid ? (await _learner.pay(hold.id)).id : hold.id;
}

Future<String?> _open(
  WidgetTester t, {
  bool? paid,
  void Function()? configure,
  AppLocale locale = AppLocale.en,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
}) async {
  String? id;
  await TestHarness.pumpApp(
    t,
    role: 'teacher',
    locale: locale,
    breakpoint: breakpoint,
    beforeLaunch: () async {
      _learner =
          sl<ConsultationRemoteDataSource>() as FixtureConsultationDataSource;
      _teacher =
          sl<TeacherConsultationRemoteDataSource>()
              as FixtureTeacherConsultationDataSource;
      if (paid != null) id = await _book(paid: paid);
      configure?.call();
    },
  );
  return id;
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<ConsultationStatus> _status(String id) async =>
    (await _learner.mine()).firstWhere((c) => c.id == id).status;

void main() {
  testWidgets('a paid booking reaches the teacher, who accepts it', (t) async {
    final id = await _open(t, paid: true);
    expect(find.text('paid question'), findsOneWidget);
    await _tap(t, _key('consultation-accept-$id'));
    expect(await _status(id!), ConsultationStatus.confirmed);
    expect(_key('consultation-accept-$id'), findsNothing);
    expect(find.text('Confirmed'), findsOneWidget);
  });

  testWidgets('declining asks first, and the learner sees it', (t) async {
    final id = await _open(t, paid: true);
    await _tap(t, _key('consultation-decline-$id'));
    await _tap(t, find.text('Close'));
    expect(await _status(id!), ConsultationStatus.awaitingTeacher);
    await _tap(t, _key('consultation-decline-$id'));
    await _tap(t, _key('consultation-decline-confirm'));
    expect(await _status(id), ConsultationStatus.declined);
    expect(find.text('paid question'), findsNothing);
  });

  testWidgets('a hold that was never paid is not a request', (t) async {
    await _open(t, paid: false);
    expect(find.text('unpaid question'), findsNothing);
  });

  testWidgets('a request the learner cancelled cannot be accepted', (t) async {
    final id = await _open(t, paid: true);
    _learner.move(id!, ConsultationStatus.cancelled);
    await _tap(t, _key('consultation-accept-$id'));
    expect(await _status(id), ConsultationStatus.cancelled);
    expect(find.textContaining("couldn't record"), findsOneWidget);
    expect(find.text('paid question'), findsNothing);
    await t.pump(const Duration(seconds: 10));
    await t.pumpAndSettle();
  });

  testWidgets('no buttons when the server confirms by itself', (t) async {
    await _open(t, configure: () => _teacher.asksTeacher = false);
    expect(_key('teacher-requests'), findsOneWidget);
    expect(
      _key(
        'consultation-accept-${FixtureTeacherConsultationDataSource.sampleId}',
      ),
      findsNothing,
    );
  });

  testWidgets('Arabic on a compact phone', (t) async {
    await _open(
      t,
      locale: AppLocale.ar,
      breakpoint: ScreenBreakpoint.compactPhone,
    );
    expect(find.text('طلبات الاستشارة'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}

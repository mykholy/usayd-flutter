import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/base/main_app.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_auth_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_consultation_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_teacher_consultation_data_source.dart';
import 'package:usayd_flutter/features/consultation/data/datasources/consultation_remote_data_source.dart';
import 'package:usayd_flutter/features/consultation/data/datasources/teacher_consultation_remote_data_source.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_request.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/teacher_consultation_repository.dart';
import 'package:usayd_flutter/features/consultation/presentation/consultation_mine_screen.dart';
import 'package:usayd_flutter/features/consultation/presentation/view_models/teacher_consultations_view_model.dart';

import '../../helpers/test_harness.dart';

/// USYD-801 · the teacher is told of a paid booking and answers it.

class _Gated implements TeacherConsultationRepository {
  _Gated(this.gate);

  final Future<void> gate;
  var accepts = 0;

  @override
  Future<void> accept({required String id, required String idempotencyKey}) {
    accepts++;
    return gate;
  }

  @override
  Future<List<ConsultationRequest>> requests() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

late FixtureConsultationDataSource _learner;
late FixtureTeacherConsultationDataSource _teacher;

/// A learner's booking made by the sample server: paid, or only held.
Future<String> _book({bool paid = true, String teacher = 'teacher-1'}) async {
  final day = DateTime.now().toUtc().add(const Duration(days: 20));
  final hold = await _learner.hold(
    teacherId: teacher,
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

Future<void> _learnerList(WidgetTester t) async {
  unawaited(
    Navigator.of(
      t.element(find.byType(UsaydMobileScaffold).first),
      rootNavigator: true,
    ).push(
      MaterialPageRoute<void>(builder: (_) => const ConsultationMineScreen()),
    ),
  );
  await t.pumpAndSettle();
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
    // What the learner then sees, from the same sample store.
    await _learnerList(t);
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
    await _learnerList(t);
    expect(find.text('Declined by the teacher'), findsOneWidget);
  });

  testWidgets('another teacher’s booking is not listed', (t) async {
    await _open(t);
    await _book(teacher: 'teacher-4');
    await t
        .widget<UsaydMobileScaffold>(find.byType(UsaydMobileScaffold).first)
        .onRefresh!();
    await t.pumpAndSettle();
    expect(find.text('paid question'), findsNothing);
  });

  testWidgets('time in the teacher’s zone, and named buttons', (t) async {
    final id = await _open(t, paid: true);
    // 09:30 UTC is 11:30 or 12:30 in Cairo.
    expect(find.textContaining(RegExp(r'(11|12):30')), findsWidgets);
    expect(find.textContaining('9:30'), findsNothing);
    final label = t.getSemantics(_key('consultation-accept-$id')).label;
    expect(label, allOf(contains('Accept'), contains('يوسف'), contains(':30')));
  });

  test('a second answer while one is running says nothing', () async {
    final gate = Completer<void>();
    final repo = _Gated(gate.future);
    final vm = TeacherConsultationsViewModel(repository: repo);
    final first = vm.decide('a', accept: true);
    expect(await vm.decide('a', accept: true), isNull);
    gate.complete();
    expect(await first, isTrue);
    expect(repo.accepts, 1);
  });

  testWidgets('large text fits', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, paid: true, breakpoint: ScreenBreakpoint.compactPhone);
    expect(_key('teacher-requests'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('without the flag there is no section and no call', (t) async {
    TestHarness.reduceMotion(t);
    await TestHarness.configureFixtures(
      auth: FixtureAuthDataSource(startSignedIn: true, role: 'teacher'),
      flags: const FeatureFlags(),
    );
    await t.pumpWidget(const UsaydApp());
    await t.pump(const Duration(milliseconds: 900));
    await t.pumpAndSettle();
    expect(_key('teacher-requests'), findsNothing);
    final data =
        sl<TeacherConsultationRemoteDataSource>()
            as FixtureTeacherConsultationDataSource;
    expect(data.reads, 0);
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

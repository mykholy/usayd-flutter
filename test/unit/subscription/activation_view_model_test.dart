import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_activation_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/activation_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/activation_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/lesson_calendar.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/activation_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

({
  FixtureActivationDataSource data,
  FixtureLessonCalendar calendar,
  FixtureScenario s,
  ActivationViewModel vm,
})
_make([LessonCalendar? override]) {
  final s = FixtureScenario();
  final data = FixtureActivationDataSource(
    s,
    FixtureTime(FixedClock(DateTime.utc(2026, 12, 9, 10))),
  );
  final calendar = FixtureLessonCalendar();
  return (
    data: data,
    calendar: calendar,
    s: s,
    vm: ActivationViewModel(
      repository: ActivationRepositoryImpl(data),
      calendar: override ?? calendar,
    ),
  );
}

void main() {
  group('the outcomes', () {
    test('every held time became a lesson', () async {
      final t = _make();
      await t.vm.load();
      final a = t.vm.activation.state.data!;
      expect(a.outcome, ActivationOutcome.booked);
      expect(a.lessons, hasLength(8));
      expect(a.toBook, 0);
      expect(a.creditsAdded, 8);
      expect(t.vm.first!.startUtc, a.lessons.first.startUtc);
    });

    test(
      'some times were lost: the rest is booked, credits are safe',
      () async {
        final t = _make()..data.outcome = ActivationOutcome.partial;
        await t.vm.load();
        final a = t.vm.activation.state.data!;
        expect(a.lessons, hasLength(5));
        expect(a.toBook, 3);
        expect(a.creditsAdded, 8);
      },
    );

    test('credits first: no dates yet', () async {
      final t = _make()..data.outcome = ActivationOutcome.creditsFirst;
      await t.vm.load();
      final a = t.vm.activation.state.data!;
      expect(a.lessons, isEmpty);
      expect(a.toBook, 8);
      expect(t.vm.first, isNull);
    });

    test('still processing, then settled on the next ask', () async {
      final t = _make()..data.processingReads = 1;
      await t.vm.load();
      expect(t.vm.activation.state.data!.outcome, ActivationOutcome.processing);
      expect(t.vm.activation.state.data!.lessons, isEmpty);
      await t.vm.load();
      expect(t.vm.activation.state.data!.outcome, ActivationOutcome.booked);
    });

    test('auto-renew off shows the end date, not a renewal', () async {
      final t = _make()..data.autoRenew = false;
      await t.vm.load();
      final a = t.vm.activation.state.data!;
      expect(a.renewsUtc, isNull);
      expect(a.endsUtc, isNotNull);
    });

    test(
      'a failed read is not a blank screen and can be asked again',
      () async {
        final t = _make();
        t.s.value = FixtureState.offline;
        await t.vm.load();
        expect(t.vm.activation.state, isA<GenericErrorState<Activation?>>());
        t.s.value = FixtureState.data;
        await t.vm.load();
        expect(t.vm.activation.state.data, isNotNull);
      },
    );
  });

  group('book the rest', () {
    test(
      'the draft gets the plan and the teacher, with no old times',
      () async {
        final t = _make()..data.outcome = ActivationOutcome.partial;
        await t.vm.load();
        final draft = SubscribeDraft();
        expect(t.vm.prepareBooking(draft), isTrue);
        expect(draft.teacherId, 'teacher-1');
        expect(draft.selection!.planId, 'plan-steady');
        expect(draft.pattern, isNull);
      },
    );

    test('nothing to prefill when everything is booked', () async {
      final t = _make();
      await t.vm.load();
      final draft = SubscribeDraft();
      expect(t.vm.prepareBooking(draft), isFalse);
      expect(draft.teacherId, isNull);
    });
  });

  group('calendar', () {
    test('add all puts every lesson in', () async {
      final t = _make();
      await t.vm.load();
      await t.vm.addAll();
      expect(t.vm.calendarState.state.data, CalendarState.added);
      expect(t.calendar.added, hasLength(8));
      expect(t.vm.inCalendar.state.data, hasLength(8));
    });

    test('one lesson only', () async {
      final t = _make();
      await t.vm.load();
      final one = t.vm.activation.state.data!.lessons[2];
      await t.vm.addOne(one);
      expect(t.calendar.added, {one.id});
      expect(t.vm.inCalendar.state.data, {one.id});
    });

    test('adding again changes nothing', () async {
      final t = _make();
      await t.vm.load();
      await t.vm.addAll();
      await t.vm.addAll();
      expect(t.calendar.added, hasLength(8));
    });

    test('denied: nothing is added, and settings can be opened', () async {
      final t = _make()..calendar.allowed = false;
      await t.vm.load();
      await t.vm.addAll();
      expect(t.vm.calendarState.state.data, CalendarState.denied);
      expect(t.vm.inCalendar.state.data, isEmpty);
      expect(await t.vm.openSettings(), isTrue);
      expect(t.calendar.settingsOpened, 1);
    });

    test('allowed after the learner changed their mind', () async {
      final t = _make()..calendar.allowed = false;
      await t.vm.load();
      await t.vm.addAll();
      t.calendar.allowed = true;
      await t.vm.addAll();
      expect(t.vm.calendarState.state.data, CalendarState.added);
    });

    test('a calendar that fails says so and adds nothing', () async {
      final t = _make()..calendar.broken = true;
      await t.vm.load();
      await t.vm.addAll();
      expect(t.vm.calendarState.state.data, CalendarState.failed);
      expect(t.vm.inCalendar.state.data, isEmpty);
    });

    test('a build without a calendar says so and never pretends', () async {
      final t = _make(const UnavailableLessonCalendar());
      await t.vm.load();
      await t.vm.addAll();
      expect(t.vm.calendarState.state.data, CalendarState.unavailable);
      expect(t.vm.inCalendar.state.data, isEmpty);
    });

    test('credits first has no lessons to add', () async {
      final t = _make()..data.outcome = ActivationOutcome.creditsFirst;
      await t.vm.load();
      await t.vm.addAll();
      expect(t.vm.calendarState.state.data, CalendarState.idle);
    });
  });
}

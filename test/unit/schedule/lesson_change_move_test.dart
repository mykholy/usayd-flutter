import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_lesson_change_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/schedule/data/repositories/lesson_change_repository_impl.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/credits_left_view_model.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/makeup_view_model.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/reschedule_view_model.dart';

final _now = DateTime.utc(2026, 12, 9, 10);

({
  FixtureLessonChangeDataSource data,
  FixtureScenario s,
  LessonChangeRepositoryImpl repo,
  FixtureTime time,
})
_make() {
  final s = FixtureScenario();
  final time = FixtureTime(FixedClock(_now));
  final data = FixtureLessonChangeDataSource(s, time);
  return (data: data, s: s, repo: LessonChangeRepositoryImpl(data), time: time);
}

RescheduleViewModel _move(dynamic t, String id) => RescheduleViewModel(
  repository: t.repo,
  clock: FixedClock(_now),
  bookingId: id,
);

void main() {
  group('reschedule', () {
    test('free move: confirmed at once, the credit is not touched', () async {
      final t = _make();
      final vm = _move(t, 'b3');
      await vm.start();
      expect(vm.phase.state.data, ReschedulePhase.ready);
      expect(vm.options.state.data!.needsApproval, isFalse);
      final slot = vm.options.state.data!.slots.first;
      vm.select(slot);
      await vm.confirm();
      expect(vm.phase.state.data, ReschedulePhase.confirmed);
      expect(vm.result.state.data!.newStartUtc, slot);
      expect(t.data.changes.moved['b3'], slot);
      vm.dispose();
    });

    test('needs the teacher: a request is sent, the lesson stays', () async {
      final t = _make();
      final vm = _move(t, 'b2');
      await vm.start();
      expect(vm.options.state.data!.needsApproval, isTrue);
      vm.select(vm.options.state.data!.slots.first);
      await vm.confirm();
      expect(vm.phase.state.data, ReschedulePhase.requested);
      expect(vm.result.state.data!.request, isNotNull);
      expect(t.data.changes.moved, isEmpty);
      vm.dispose();
    });

    test('both zones come from the server', () async {
      final t = _make();
      final vm = _move(t, 'b3');
      await vm.start();
      final o = vm.options.state.data!;
      expect(o.learnerZoneId, 'Asia/Riyadh');
      expect(o.teacherZoneId, 'Africa/Cairo');
      vm.dispose();
    });

    test('nothing is sent without a chosen time', () async {
      final t = _make();
      final vm = _move(t, 'b3');
      await vm.start();
      await vm.confirm();
      expect(vm.phase.state.data, ReschedulePhase.ready);
      expect(t.data.changes.moved, isEmpty);
      vm.dispose();
    });

    test('no free time: the no-room state', () async {
      final t = _make();
      final vm = _move(t, 'b3');
      for (var d = 0; d <= 40; d++) {
        for (final h in const [13, 14, 16, 17]) {
          t.data.takenSlots.add(t.time.dayUtc(d, h));
        }
      }
      await vm.start();
      expect(vm.phase.state.data, ReschedulePhase.noRoom);
      vm.dispose();
    });

    test('slot taken meanwhile: times reload and the slot is marked', () async {
      final t = _make();
      final vm = _move(t, 'b3');
      await vm.start();
      final slot = vm.options.state.data!.slots.first;
      vm.select(slot);
      t.data.takenSlots.add(slot);
      await vm.confirm();
      expect(vm.phase.state.data, ReschedulePhase.ready);
      expect(vm.taken.state.data, {slot});
      expect(vm.selected.state.data, isNull);
      expect(vm.options.state.data!.slots, isNot(contains(slot)));
      expect(t.data.changes.moved, isEmpty);
      vm.dispose();
    });

    test('a failed confirmation keeps the lesson and can be retried', () async {
      final t = _make();
      final vm = _move(t, 'b3');
      await vm.start();
      final slot = vm.options.state.data!.slots.first;
      vm.select(slot);
      t.s.value = FixtureState.offline;
      await vm.confirm();
      expect(vm.phase.state.data, ReschedulePhase.failed);
      expect(t.data.changes.moved, isEmpty);
      t.s.value = FixtureState.data;
      vm.backToTimes();
      expect(vm.phase.state.data, ReschedulePhase.ready);
      await vm.confirm();
      expect(vm.phase.state.data, ReschedulePhase.confirmed);
      expect(t.data.changes.moved, {'b3': slot});
      vm.dispose();
    });
  });

  group('makeup lesson', () {
    MakeupViewModel make(dynamic t) =>
        MakeupViewModel(repository: t.repo, offerId: 'm1');

    test('accept: a slot is booked with the returned credit', () async {
      final t = _make();
      final vm = make(t);
      await vm.start();
      expect(vm.phase.state.data, MakeupPhase.ready);
      final slot = vm.offer.state.data!.slots.first;
      vm.select(slot);
      await vm.accept();
      expect(vm.phase.state.data, MakeupPhase.booked);
      expect(vm.bookedAt.state.data, slot);
      vm.dispose();
    });

    test('keep the credit: no lesson is booked', () async {
      final t = _make();
      final vm = make(t);
      await vm.start();
      await vm.keepCredit();
      expect(vm.phase.state.data, MakeupPhase.kept);
      expect(t.data.changes.bookedOffers, isEmpty);
      expect(t.data.changes.keptOffers, {'m1'});
      vm.dispose();
    });

    test('an offer that ran out says so', () async {
      final t = _make();
      t.data.offerExpired = true;
      final vm = make(t);
      await vm.start();
      expect(vm.phase.state.data, MakeupPhase.expired);
      vm.dispose();
    });

    test('the offer runs out while the learner is choosing', () async {
      final t = _make();
      final vm = make(t);
      await vm.start();
      vm.select(vm.offer.state.data!.slots.first);
      t.data.offerExpired = true;
      await vm.accept();
      expect(vm.phase.state.data, MakeupPhase.expired);
      expect(t.data.changes.bookedOffers, isEmpty);
      vm.dispose();
    });

    test('slot taken: times reload and the slot is marked', () async {
      final t = _make();
      final vm = make(t);
      await vm.start();
      final slot = vm.offer.state.data!.slots.first;
      vm.select(slot);
      t.data.takenSlots.add(slot);
      await vm.accept();
      expect(vm.phase.state.data, MakeupPhase.ready);
      expect(vm.taken.state.data, {slot});
      vm.dispose();
    });

    test('nothing is booked without a chosen time', () async {
      final t = _make();
      final vm = make(t);
      await vm.start();
      await vm.accept();
      expect(vm.phase.state.data, MakeupPhase.ready);
      vm.dispose();
    });
  });

  group('extra lesson with credits', () {
    test(
      'with credits: the count and renewal date are the server\'s',
      () async {
        final t = _make();
        final vm = CreditsLeftViewModel(repository: t.repo);
        await vm.load();
        final c = vm.credits.state.data!;
        expect(c.available, 3);
        expect(c.nextRenewalUtc, isNotNull);
        vm.dispose();
      },
    );

    test('no credits: only what the server allows is offered', () async {
      final t = _make();
      t.data.credits = 0;
      t.data.canTopUp = false;
      final vm = CreditsLeftViewModel(repository: t.repo);
      await vm.load();
      final c = vm.credits.state.data!;
      expect(c.available, 0);
      expect(c.canTopUp, isFalse);
      expect(c.canChangePlan, isTrue);
      vm.dispose();
    });

    test('empty scenario: zero credits', () async {
      final t = _make();
      t.s.value = FixtureState.empty;
      final vm = CreditsLeftViewModel(repository: t.repo);
      await vm.load();
      expect(vm.credits.state.data!.available, 0);
      vm.dispose();
    });
  });
}

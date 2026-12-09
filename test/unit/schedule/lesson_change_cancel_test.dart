import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_lesson_change_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/schedule/data/repositories/lesson_change_repository_impl.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/lesson_change_entities.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/cancel_lesson_view_model.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/lesson_manage_view_model.dart';

final _now = DateTime.utc(2026, 12, 9, 10);

({
  FixtureLessonChangeDataSource data,
  FixtureScenario s,
  LessonChangeRepositoryImpl repo,
})
_make() {
  final s = FixtureScenario();
  final data = FixtureLessonChangeDataSource(s, FixtureTime(FixedClock(_now)));
  return (data: data, s: s, repo: LessonChangeRepositoryImpl(data));
}

void main() {
  group('manage: what the server allows', () {
    test('an open lesson can be cancelled and moved', () async {
      final t = _make();
      final vm = LessonManageViewModel(repository: t.repo, bookingId: 'b3');
      await vm.load();
      final m = vm.manage.state.data!;
      expect(m.canCancel, isTrue);
      expect(m.canReschedule, isTrue);
      expect(m.request, isNull);
      expect(m.makeupOfferId, isNull);
      vm.dispose();
    });

    test(
      'a lesson the teacher missed carries a makeup offer and a note',
      () async {
        final t = _make();
        final vm = LessonManageViewModel(repository: t.repo, bookingId: 'b-1');
        await vm.load();
        final m = vm.manage.state.data!;
        expect(m.canCancel, isFalse);
        expect(m.makeupOfferId, 'm1');
        expect(m.outcomeNote, isNotNull);
        vm.dispose();
      },
    );

    test('a pending request blocks a second move', () async {
      final t = _make();
      final vm = LessonManageViewModel(repository: t.repo, bookingId: 'b2');
      await t.data.reschedule(
        bookingId: 'b2',
        newStartUtc: DateTime.utc(2026, 12, 10, 13),
        idempotencyKey: 'k',
      );
      await vm.load();
      final m = vm.manage.state.data!;
      expect(m.request!.status, RescheduleRequestStatus.pending);
      expect(m.canReschedule, isFalse);
      expect(m.canCancel, isTrue);
      vm.dispose();
    });

    for (final status in RescheduleRequestStatus.values) {
      test('a $status request is shown as the server says', () async {
        final t = _make();
        await t.data.reschedule(
          bookingId: 'b2',
          newStartUtc: DateTime.utc(2026, 12, 10, 13),
          idempotencyKey: 'k',
        );
        t.data.requestStatus = status;
        final vm = LessonManageViewModel(repository: t.repo, bookingId: 'b2');
        await vm.load();
        final r = vm.manage.state.data!.request!;
        expect(r.status, status);
        expect(
          r.alternatives,
          status == RescheduleRequestStatus.declined ? isNotEmpty : isEmpty,
        );
        vm.dispose();
      });
    }
  });

  group('cancel a lesson', () {
    test('in time: the preview says the credit comes back', () async {
      final t = _make();
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b3');
      await vm.start();
      expect(vm.phase.state.data, CancelPhase.ready);
      expect(vm.preview.state.data!.outcome, CreditOutcome.returned);
      await vm.confirm();
      expect(vm.phase.state.data, CancelPhase.done);
      expect(vm.result.state.data!.outcome, CreditOutcome.returned);
      expect(t.data.changes.cancelled, contains('b3'));
      vm.dispose();
    });

    test('late: the preview says the credit is used', () async {
      final t = _make();
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b1');
      await vm.start();
      expect(vm.preview.state.data!.outcome, CreditOutcome.used);
      await vm.confirm();
      expect(vm.result.state.data!.outcome, CreditOutcome.used);
      vm.dispose();
    });

    test('nothing is cancelled before the learner confirms', () async {
      final t = _make();
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b3');
      await vm.start();
      expect(t.data.changes.cancelled, isEmpty);
      vm.dispose();
    });

    test('confirming twice cancels once', () async {
      final t = _make();
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b3');
      await vm.start();
      await vm.confirm();
      await vm.confirm();
      expect(vm.phase.state.data, CancelPhase.done);
      expect(t.data.changes.cancelled, {'b3'});
      vm.dispose();
    });

    test('outcome changed: the new outcome is shown, not applied', () async {
      final t = _make();
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b3');
      await vm.start();
      t.data.outcomeChangesOnConfirm = true;
      await vm.confirm();
      expect(vm.phase.state.data, CancelPhase.outcomeChanged);
      expect(t.data.changes.cancelled, isEmpty);
      vm.acknowledgeChange();
      expect(vm.phase.state.data, CancelPhase.ready);
      await vm.confirm();
      expect(vm.phase.state.data, CancelPhase.done);
      vm.dispose();
    });

    test('a failed confirmation can be retried', () async {
      final t = _make();
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b3');
      await vm.start();
      t.s.value = FixtureState.offline;
      await vm.confirm();
      expect(vm.phase.state.data, CancelPhase.failed);
      expect(vm.lastFailure, isNotNull);
      expect(t.data.changes.cancelled, isEmpty);
      t.s.value = FixtureState.data;
      await vm.retry();
      expect(vm.phase.state.data, CancelPhase.done);
      expect(t.data.changes.cancelled, {'b3'});
      vm.dispose();
    });

    test('a failed preview shows the failure, with no confirm', () async {
      final t = _make();
      t.s.value = FixtureState.error;
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b3');
      await vm.start();
      expect(vm.phase.state.data, CancelPhase.failed);
      await vm.confirm();
      expect(t.data.changes.cancelled, isEmpty);
      t.s.value = FixtureState.data;
      await vm.retry();
      expect(vm.phase.state.data, CancelPhase.ready);
      vm.dispose();
    });
  });
}

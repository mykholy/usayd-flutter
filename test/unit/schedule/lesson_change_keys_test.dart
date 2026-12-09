import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_lesson_change_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/schedule/data/repositories/lesson_change_repository_impl.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/lesson_change_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/repositories/lesson_change_repository.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/cancel_lesson_view_model.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/makeup_view_model.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/reschedule_view_model.dart';

/// Passes every call through and remembers the Idempotency-Keys it was sent.
class _Recording implements LessonChangeRepository {
  _Recording(this._inner);

  final LessonChangeRepositoryImpl _inner;
  final cancelKeys = <String>[];
  final moveKeys = <String>[];
  final acceptKeys = <String>[];
  final keepKeys = <String>[];

  @override
  Future<LessonManage> getManage(String bookingId) =>
      _inner.getManage(bookingId);

  @override
  Future<CancelPreview> previewCancel(String bookingId) =>
      _inner.previewCancel(bookingId);

  @override
  Future<CancelResult> cancel({
    required String bookingId,
    required String previewId,
    required String idempotencyKey,
  }) {
    cancelKeys.add(idempotencyKey);
    return _inner.cancel(
      bookingId: bookingId,
      previewId: previewId,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<SlotOptions> getRescheduleSlots({
    required String bookingId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => _inner.getRescheduleSlots(
    bookingId: bookingId,
    fromUtc: fromUtc,
    toUtc: toUtc,
  );

  @override
  Future<RescheduleResult> reschedule({
    required String bookingId,
    required DateTime newStartUtc,
    required String idempotencyKey,
  }) {
    moveKeys.add(idempotencyKey);
    return _inner.reschedule(
      bookingId: bookingId,
      newStartUtc: newStartUtc,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<MakeupOffer> getMakeupOffer(String offerId) =>
      _inner.getMakeupOffer(offerId);

  @override
  Future<DateTime> acceptMakeup({
    required String offerId,
    required DateTime startUtc,
    required String idempotencyKey,
  }) {
    acceptKeys.add(idempotencyKey);
    return _inner.acceptMakeup(
      offerId: offerId,
      startUtc: startUtc,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<void> keepCredit({
    required String offerId,
    required String idempotencyKey,
  }) {
    keepKeys.add(idempotencyKey);
    return _inner.keepCredit(offerId: offerId, idempotencyKey: idempotencyKey);
  }

  @override
  Future<CreditsLeft> getCreditsLeft() => _inner.getCreditsLeft();
}

final _now = DateTime.utc(2026, 12, 9, 10);

({FixtureLessonChangeDataSource data, FixtureScenario s, _Recording repo})
_make() {
  final s = FixtureScenario();
  final data = FixtureLessonChangeDataSource(s, FixtureTime(FixedClock(_now)));
  return (data: data, s: s, repo: _Recording(LessonChangeRepositoryImpl(data)));
}

void main() {
  group('cancel keys', () {
    test('a retry after a failure sends the same key', () async {
      final t = _make();
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b3');
      await vm.start();
      t.s.value = FixtureState.offline;
      await vm.confirm();
      t.s.value = FixtureState.data;
      await vm.retry();
      expect(t.repo.cancelKeys, hasLength(2));
      expect(t.repo.cancelKeys[1], t.repo.cancelKeys[0]);
      vm.dispose();
    });

    test('confirming a changed outcome sends a new key', () async {
      final t = _make();
      final vm = CancelLessonViewModel(repository: t.repo, bookingId: 'b3');
      await vm.start();
      t.data.outcomeChangesOnConfirm = true;
      await vm.confirm();
      vm.acknowledgeChange();
      await vm.confirm();
      expect(t.repo.cancelKeys, hasLength(2));
      expect(t.repo.cancelKeys[1], isNot(t.repo.cancelKeys[0]));
      vm.dispose();
    });
  });

  group('reschedule keys', () {
    RescheduleViewModel move(_Recording r) => RescheduleViewModel(
      repository: r,
      clock: FixedClock(_now),
      bookingId: 'b3',
    );

    test('a retry of the same time sends the same key', () async {
      final t = _make();
      final vm = move(t.repo);
      await vm.start();
      vm.select(vm.options.state.data!.slots.first);
      t.s.value = FixtureState.offline;
      await vm.confirm();
      t.s.value = FixtureState.data;
      await vm.retry();
      await vm.confirm();
      expect(t.repo.moveKeys, hasLength(2));
      expect(t.repo.moveKeys[1], t.repo.moveKeys[0]);
      vm.dispose();
    });

    test('another time sends a different key', () async {
      final t = _make();
      final vm = move(t.repo);
      await vm.start();
      final slots = vm.options.state.data!.slots;
      vm.select(slots[0]);
      t.data.takenSlots.add(slots[0]);
      await vm.confirm();
      vm.select(vm.options.state.data!.slots.first);
      await vm.confirm();
      expect(t.repo.moveKeys, hasLength(2));
      expect(t.repo.moveKeys[1], isNot(t.repo.moveKeys[0]));
      vm.dispose();
    });
  });

  group('makeup keys', () {
    MakeupViewModel offer(_Recording r) =>
        MakeupViewModel(repository: r, offerId: 'm1');

    test('another time after a taken one sends a different key', () async {
      final t = _make();
      final vm = offer(t.repo);
      await vm.start();
      final slots = vm.offer.state.data!.slots;
      vm.select(slots[0]);
      t.data.takenSlots.add(slots[0]);
      await vm.accept();
      vm.select(vm.offer.state.data!.slots.first);
      await vm.accept();
      expect(t.repo.acceptKeys, hasLength(2));
      expect(t.repo.acceptKeys[1], isNot(t.repo.acceptKeys[0]));
      vm.dispose();
    });

    test('a retry of the same time sends the same key', () async {
      final t = _make();
      final vm = offer(t.repo);
      await vm.start();
      vm.select(vm.offer.state.data!.slots.first);
      t.s.value = FixtureState.offline;
      await vm.accept();
      t.s.value = FixtureState.data;
      await vm.retry();
      await vm.accept();
      expect(t.repo.acceptKeys, hasLength(2));
      expect(t.repo.acceptKeys[1], t.repo.acceptKeys[0]);
      vm.dispose();
    });

    test('keeping the credit again sends the same key', () async {
      final t = _make();
      final vm = offer(t.repo);
      await vm.start();
      t.s.value = FixtureState.offline;
      await vm.keepCredit();
      t.s.value = FixtureState.data;
      await vm.retry();
      await vm.keepCredit();
      expect(t.repo.keepKeys, hasLength(2));
      expect(t.repo.keepKeys[1], t.repo.keepKeys[0]);
      vm.dispose();
    });
  });
}

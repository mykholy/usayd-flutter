import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_refund_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/refund_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/refund_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/refund_repository.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/refund_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/refunds_view_model.dart';

/// Passes every call through and remembers what it was sent.
class Recording implements RefundRepository {
  Recording(this._inner);

  final RefundRepositoryImpl _inner;
  final keys = <String>[];
  final previews = <String>[];

  @override
  Future<List<RefundRequest>> getRefunds({String? learnerId}) =>
      _inner.getRefunds();

  @override
  Future<RefundForm> getRefundForm(String paymentId) =>
      _inner.getRefundForm(paymentId);

  @override
  Future<RefundPreview> previewRefund({
    required String paymentId,
    required String reasonId,
    String? note,
  }) {
    previews.add(reasonId);
    return _inner.previewRefund(
      paymentId: paymentId,
      reasonId: reasonId,
      note: note,
    );
  }

  @override
  Future<RefundRequest> requestRefund({
    required String paymentId,
    required String previewId,
    required String reasonId,
    required String idempotencyKey,
    String? note,
  }) {
    keys.add(idempotencyKey);
    return _inner.requestRefund(
      paymentId: paymentId,
      previewId: previewId,
      reasonId: reasonId,
      idempotencyKey: idempotencyKey,
      note: note,
    );
  }
}

({FixtureRefundDataSource data, FixtureScenario s, Recording repo}) _make() {
  final s = FixtureScenario();
  final data = FixtureRefundDataSource(
    s,
    FixtureTime(FixedClock(DateTime.utc(2026, 12, 9, 10))),
  );
  return (data: data, s: s, repo: Recording(RefundRepositoryImpl(data)));
}

RefundViewModel _vm(Recording r, [String payment = 'p1']) =>
    RefundViewModel(repository: r, paymentId: payment);

Future<RefundViewModel> _review(Recording r, {String reason = 'plan'}) async {
  final vm = _vm(r);
  await vm.start();
  vm.pick(reason);
  await vm.showPreview();
  return vm;
}

void main() {
  group('who may ask', () {
    test('an eligible payment goes to the reasons', () async {
      final vm = _vm(_make().repo);
      await vm.start();
      expect(vm.phase.state.data, RefundPhase.choose);
      expect(vm.form.state.data!.reasons, hasLength(3));
      vm.dispose();
    });

    test('a payment the server refuses shows its reason', () async {
      final vm = _vm(_make().repo, 'p2');
      await vm.start();
      expect(vm.phase.state.data, RefundPhase.notEligible);
      expect(vm.form.state.data!.notEligibleReason!.en, contains('window'));
      vm.dispose();
    });

    test('a child is sent to the guardian', () async {
      final t = _make()..data.guardianOnly = true;
      final vm = _vm(t.repo);
      await vm.start();
      expect(vm.phase.state.data, RefundPhase.guardianOnly);
      vm.dispose();
    });

    test('a server that cannot be reached fails and can start again', () async {
      final t = _make();
      t.s.value = FixtureState.offline;
      final vm = _vm(t.repo);
      await vm.start();
      expect(vm.phase.state.data, RefundPhase.failed);
      t.s.value = FixtureState.data;
      await vm.retry();
      expect(vm.phase.state.data, RefundPhase.choose);
      vm.dispose();
    });

    test('no preview without a reason', () async {
      final vm = _vm(_make().repo);
      await vm.start();
      await vm.showPreview();
      expect(vm.phase.state.data, RefundPhase.choose);
      vm.dispose();
    });
  });

  group('one open request per payment', () {
    for (final status in RefundStatus.values) {
      test('${status.name}: the request is shown, not a new form', () async {
        final t = _make()..data.existing = status;
        final vm = _vm(t.repo);
        await vm.start();
        expect(vm.phase.state.data, RefundPhase.tracking);
        expect(vm.request.state.data!.status, status);
        vm.dispose();
      });
    }

    test('a second ask while the first is open shows the first', () async {
      final t = _make();
      final late = await _review(t.repo);
      final early = await _review(t.repo);
      await early.confirm();
      expect(early.phase.state.data, RefundPhase.done);
      await late.confirm();
      expect(late.phase.state.data, RefundPhase.tracking);
      expect(late.request.state.data!.id, early.request.state.data!.id);
      early.dispose();
      late.dispose();
    });
  });

  group('preview and confirm', () {
    test('the preview is the server\'s, and nothing is asked yet', () async {
      final t = _make();
      final vm = await _review(t.repo);
      expect(vm.phase.state.data, RefundPhase.review);
      expect(vm.preview.state.data!.amount.minor, 29900);
      expect(vm.preview.state.data!.deduction!.minor, 5000);
      expect(t.repo.keys, isEmpty);
      vm.dispose();
    });

    test('confirming makes the request', () async {
      final t = _make();
      final vm = await _review(t.repo);
      await vm.confirm();
      expect(vm.phase.state.data, RefundPhase.done);
      expect(vm.request.state.data!.status, RefundStatus.requested);
      vm.dispose();
    });

    test('a failed confirm leaves nothing requested and retries', () async {
      final t = _make();
      final vm = await _review(t.repo);
      t.s.value = FixtureState.offline;
      await vm.confirm();
      expect(vm.phase.state.data, RefundPhase.failed);
      t.s.value = FixtureState.data;
      await vm.retry();
      expect(vm.phase.state.data, RefundPhase.done);
      vm.dispose();
    });

    test(
      'a refresh failure while previewing fails and keeps the form',
      () async {
        final t = _make();
        final vm = _vm(t.repo);
        await vm.start();
        vm.pick('plan');
        t.s.value = FixtureState.offline;
        await vm.showPreview();
        expect(vm.phase.state.data, RefundPhase.failed);
        t.s.value = FixtureState.data;
        await vm.retry();
        expect(vm.phase.state.data, RefundPhase.choose);
        vm.dispose();
      },
    );
  });

  group('Idempotency-Key', () {
    test('a retry of the same decision reuses its key', () async {
      final t = _make();
      final vm = await _review(t.repo);
      t.s.value = FixtureState.offline;
      await vm.confirm();
      t.s.value = FixtureState.data;
      await vm.retry();
      expect(t.repo.keys, hasLength(2));
      expect(t.repo.keys[0], t.repo.keys[1]);
      vm.dispose();
    });

    test('a different reason is a new decision with a new key', () async {
      final t = _make();
      final vm = await _review(t.repo);
      t.s.value = FixtureState.offline;
      await vm.confirm();
      t.s.value = FixtureState.data;
      vm.phase.onUpdateData(RefundPhase.choose);
      vm.pick('teacher');
      await vm.showPreview();
      await vm.confirm();
      expect(t.repo.keys, hasLength(2));
      expect(t.repo.keys[0], isNot(t.repo.keys[1]));
      vm.dispose();
    });

    test('a changed note is a new decision with a new key', () async {
      final t = _make();
      final vm = await _review(t.repo);
      t.s.value = FixtureState.offline;
      await vm.confirm();
      t.s.value = FixtureState.data;
      vm.phase.onUpdateData(RefundPhase.review);
      vm.edit();
      vm.write('Moving abroad');
      await vm.showPreview();
      await vm.confirm();
      expect(t.repo.keys[0], isNot(t.repo.keys[1]));
      vm.dispose();
    });

    test(
      'a preview that moved is read again, then confirmed with a new key',
      () async {
        final t = _make();
        final vm = await _review(t.repo);
        t.data.changesOnConfirm = true;
        await vm.confirm();
        expect(vm.phase.state.data, RefundPhase.changed);
        expect(vm.preview.state.data!.amount.minor, 28900);
        expect(t.data.existing, isNull);
        vm.acknowledgeChange();
        await vm.confirm();
        expect(vm.phase.state.data, RefundPhase.done);
        expect(t.repo.keys, hasLength(2));
        expect(t.repo.keys[0], isNot(t.repo.keys[1]));
        vm.dispose();
      },
    );
  });

  group('the list of requests', () {
    test('by payment, and a failed read keeps the last good view', () async {
      final t = _make()..data.existing = RefundStatus.underReview;
      final vm = RefundsViewModel(repository: t.repo);
      await vm.load();
      expect(vm.byPayment.state.data['p1']!.status, RefundStatus.underReview);
      t.s.value = FixtureState.offline;
      await vm.load();
      expect(vm.byPayment.state.data, hasLength(1));
      vm.dispose();
    });
  });
}

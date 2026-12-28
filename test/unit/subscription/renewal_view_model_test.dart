import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_renewal_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/renewal_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/renewal_repository.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/auto_renew_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/price_change_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/price_gate_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/renew_now_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/resubscribe_prefill.dart';

/// Passes every call through and remembers what it was sent.
class Recording implements RenewalRepository {
  Recording(this._inner);

  final RenewalRepositoryImpl _inner;
  var reads = 0;
  final toggleKeys = <String>[];
  final answerKeys = <String>[];

  @override
  Future<RenewalState> getRenewal({String? learnerId}) {
    reads++;
    return _inner.getRenewal();
  }

  @override
  Future<AutoRenewPreview> previewAutoRenew({
    required bool enable,
    String? learnerId,
  }) => _inner.previewAutoRenew(enable: enable);

  @override
  Future<void> setAutoRenew({
    required String subscriptionId,
    required String previewId,
    required bool enable,
    required String idempotencyKey,
  }) {
    toggleKeys.add(idempotencyKey);
    return _inner.setAutoRenew(
      subscriptionId: subscriptionId,
      previewId: previewId,
      enable: enable,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<void> answerPriceChange({
    required String noticeId,
    required PriceAnswer answer,
    required String idempotencyKey,
  }) {
    answerKeys.add(idempotencyKey);
    return _inner.answerPriceChange(
      noticeId: noticeId,
      answer: answer,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<RenewalQuote> getRenewalQuote({String? learnerId}) =>
      _inner.getRenewalQuote();
}

final _now = DateTime.utc(2026, 12, 9, 10);

({
  FixtureRenewalDataSource data,
  FixtureBillingDataSource billing,
  FixtureScenario s,
  Recording repo,
})
_make([BillingStatus status = BillingStatus.active]) {
  final s = FixtureScenario();
  final time = FixtureTime(FixedClock(_now));
  final billing = FixtureBillingDataSource(s, time)..status = status;
  final data = FixtureRenewalDataSource(s, time, billing);
  return (
    data: data,
    billing: billing,
    s: s,
    repo: Recording(RenewalRepositoryImpl(data)),
  );
}

AutoRenewViewModel _toggle(Recording r, {required bool enable}) =>
    AutoRenewViewModel(repository: r, subscriptionId: 'sub-1', enable: enable);

void main() {
  group('auto-renew off: the consequences, then confirm', () {
    test('the preview says what happens at the end of the term', () async {
      final t = _make();
      final vm = _toggle(t.repo, enable: false);
      await vm.start();
      expect(vm.phase.state.data, AutoRenewPhase.ready);
      expect(vm.preview.state.data!.explain.en, contains('end of the term'));
      expect(vm.preview.state.data!.price, isNull);
      vm.dispose();
    });

    test('the switch moves only after the server confirms', () async {
      final t = _make();
      final vm = _toggle(t.repo, enable: false);
      await vm.start();
      expect(t.data.autoRenew, isTrue);
      await vm.confirm();
      expect(vm.phase.state.data, AutoRenewPhase.done);
      expect(t.data.autoRenew, isFalse);
      vm.dispose();
    });

    test('a failure leaves auto-renew as it was', () async {
      final t = _make();
      final vm = _toggle(t.repo, enable: false);
      await vm.start();
      t.s.value = FixtureState.offline;
      await vm.confirm();
      expect(vm.phase.state.data, AutoRenewPhase.failed);
      expect(t.data.autoRenew, isTrue);
      vm.dispose();
    });
  });

  group('auto-renew on: consent again at the current price', () {
    test('the preview carries the current price from the server', () async {
      final t = _make()..data.autoRenew = false;
      final vm = _toggle(t.repo, enable: true);
      await vm.start();
      expect(vm.preview.state.data!.price!.minor, 34900);
      expect(t.data.autoRenew, isFalse);
      await vm.confirm();
      expect(t.data.autoRenew, isTrue);
      vm.dispose();
    });

    test('a changed preview must be read and confirmed again', () async {
      final t = _make()..data.autoRenew = false;
      final vm = _toggle(t.repo, enable: true);
      await vm.start();
      final before = vm.preview.state.data!.price!.minor;
      t.data.changesOnConfirm = true;
      await vm.confirm();
      expect(vm.phase.state.data, AutoRenewPhase.changed);
      expect(vm.preview.state.data!.price!.minor, isNot(before));
      expect(t.data.autoRenew, isFalse);
      vm.acknowledgeChange();
      await vm.confirm();
      expect(vm.phase.state.data, AutoRenewPhase.done);
      expect(t.data.autoRenew, isTrue);
      expect(t.repo.toggleKeys[1], isNot(t.repo.toggleKeys[0]));
      vm.dispose();
    });

    test('a retry after a failure sends the same key', () async {
      final t = _make();
      final vm = _toggle(t.repo, enable: false);
      await vm.start();
      t.s.value = FixtureState.offline;
      await vm.confirm();
      t.s.value = FixtureState.data;
      await vm.retry();
      expect(t.repo.toggleKeys, hasLength(2));
      expect(t.repo.toggleKeys[1], t.repo.toggleKeys[0]);
      expect(t.data.autoRenew, isFalse);
      vm.dispose();
    });
  });

  group('price change blocks until answered', () {
    PriceChangeViewModel notice(Recording repo) => PriceChangeViewModel(
      repository: repo,
      notice: PriceChange(
        id: 'pc-1',
        oldPrice: const Money(34900, 'SAR'),
        newPrice: const Money(37900, 'SAR'),
        effectiveUtc: _now,
      ),
    );

    test('the server states old price, new price, date and reason', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final state = await t.repo.getRenewal();
      final c = state.priceChange!;
      expect(c.oldPrice.minor, 34900);
      expect(c.newPrice.minor, 37900);
      expect(c.effectiveUtc, isNotNull);
      expect(c.reason, isNotNull);
      expect(c.canChangePlan, isTrue);
    });

    test('Change plan only when the server allows it (D5)', () async {
      final t = _make(BillingStatus.renewalDueSoon)..data.canChangePlan = false;
      final c = (await t.repo.getRenewal()).priceChange!;
      expect(c.canChangePlan, isFalse);
    });

    test('accept records the answer; the notice is gone after', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final vm = notice(t.repo);
      await vm.answer(PriceAnswer.accept);
      expect(vm.phase.state.data, PriceChangePhase.answered);
      expect(vm.answered, PriceAnswer.accept);
      expect(t.data.autoRenew, isTrue);
      expect((await t.repo.getRenewal()).priceChange, isNull);
      vm.dispose();
    });

    test('turn off renewal answers and switches auto-renew off', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final vm = notice(t.repo);
      await vm.answer(PriceAnswer.turnOff);
      expect(vm.phase.state.data, PriceChangePhase.answered);
      expect(t.data.autoRenew, isFalse);
      vm.dispose();
    });

    test('a price that moved meanwhile needs a new answer', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final vm = notice(t.repo);
      t.data.changesOnConfirm = true;
      await vm.answer(PriceAnswer.accept);
      expect(vm.phase.state.data, PriceChangePhase.changed);
      expect(vm.notice.state.data.newPrice.minor, 38900);
      expect((await t.repo.getRenewal()).priceChange, isNotNull);
      vm.acknowledgeChange();
      await vm.answer(PriceAnswer.accept);
      expect(vm.phase.state.data, PriceChangePhase.answered);
      expect(t.repo.answerKeys[1], isNot(t.repo.answerKeys[0]));
      vm.dispose();
    });

    test('a retry of the same answer sends the same key', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final vm = notice(t.repo);
      t.s.value = FixtureState.offline;
      await vm.answer(PriceAnswer.accept);
      expect(vm.phase.state.data, PriceChangePhase.failed);
      t.s.value = FixtureState.data;
      vm.retry();
      await vm.answer(PriceAnswer.accept);
      expect(t.repo.answerKeys, hasLength(2));
      expect(t.repo.answerKeys[1], t.repo.answerKeys[0]);
      vm.dispose();
    });

    test('a different answer is a different decision', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final vm = notice(t.repo);
      t.s.value = FixtureState.offline;
      await vm.answer(PriceAnswer.accept);
      t.s.value = FixtureState.data;
      vm.retry();
      await vm.answer(PriceAnswer.turnOff);
      expect(t.repo.answerKeys[1], isNot(t.repo.answerKeys[0]));
      vm.dispose();
    });
  });

  group('the launch gate', () {
    PriceGateViewModel gate(Recording r, {bool flag = true}) =>
        PriceGateViewModel(
          repository: r,
          flags: flag
              ? const FeatureFlags(checkoutV1: true)
              : const FeatureFlags(),
        );

    test('shows an unanswered notice, again on every launch', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final first = gate(t.repo);
      await first.check(eligible: true);
      expect(first.pending.state.data, isNotNull);
      first.dispose();
      // The app is closed without answering and opened again.
      final second = gate(t.repo);
      await second.check(eligible: true);
      expect(second.pending.state.data, isNotNull);
      second.dispose();
    });

    test('is gone once answered, also on the next launch', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final g = gate(t.repo);
      await g.check(eligible: true);
      final answer = PriceChangeViewModel(
        repository: t.repo,
        notice: g.pending.state.data!,
      );
      await answer.answer(PriceAnswer.accept);
      g.answered();
      expect(g.pending.state.data, isNull);
      final next = gate(t.repo);
      await next.check(eligible: true);
      expect(next.pending.state.data, isNull);
      for (final vm in [g, next]) {
        vm.dispose();
      }
      answer.dispose();
    });

    test('does nothing with the flag off', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final g = gate(t.repo, flag: false);
      await g.check(eligible: true);
      expect(t.repo.reads, 0);
      expect(g.pending.state.data, isNull);
      g.dispose();
    });

    test('does nothing for Kids and teachers', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      final g = gate(t.repo);
      await g.check(eligible: false);
      expect(t.repo.reads, 0);
      expect(g.pending.state.data, isNull);
      g.dispose();
    });

    test('does not lock the app out when the server is unreachable', () async {
      final t = _make(BillingStatus.renewalDueSoon);
      t.s.value = FixtureState.offline;
      final g = gate(t.repo);
      await g.check(eligible: true);
      expect(g.pending.state.data, isNull);
      g.dispose();
    });

    test('no notice when nothing is pending', () async {
      final t = _make();
      final g = gate(t.repo);
      await g.check(eligible: true);
      expect(g.pending.state.data, isNull);
      g.dispose();
    });
  });

  group('renewal, past due and expiry follow the server', () {
    test('charged by the server: S7 just shows the next charge', () async {
      final t = _make();
      final s = await t.repo.getRenewal();
      expect(s.charge, RenewalCharge.server);
      expect(s.canToggle, isTrue);
      expect(s.graceEndsUtc, isNull);
    });

    test('needs the learner: Renew now gets a new quote', () async {
      final t = _make(BillingStatus.pastDue);
      final s = await t.repo.getRenewal();
      expect(s.charge, RenewalCharge.learner);
      final vm = RenewNowViewModel(repository: t.repo);
      await vm.load();
      expect(vm.quote.state.data!.total.minor, 34900);
      await vm.load();
      expect(vm.quote.state.data!.id, 'rq-2');
      vm.dispose();
    });

    test('past due: the grace end and what is at risk', () async {
      final t = _make(BillingStatus.pastDue);
      final s = await t.repo.getRenewal();
      expect(s.graceEndsUtc, isNotNull);
      expect(s.canToggle, isFalse);
      expect(s.creditsExpireUtc, isNotNull);
    });

    test('expired: the credits date and the resubscribe offer', () async {
      final t = _make(BillingStatus.expired);
      final s = await t.repo.getRenewal();
      expect(s.graceEndsUtc, isNull);
      expect(s.creditsExpireUtc, isNotNull);
      expect(s.resubscribe, isNotNull);
      expect(s.autoRenew, isFalse);
    });

    test('no resubscribe offer when the server does not allow it', () async {
      final t = _make(BillingStatus.expired);
      t.billing.canResubscribe = false;
      expect((await t.repo.getRenewal()).resubscribe, isNull);
    });

    test('never subscribed: nothing to renew', () async {
      final t = _make(BillingStatus.none);
      final s = await t.repo.getRenewal();
      expect(s.canToggle, isFalse);
      expect(s.charge, isNull);
      expect(s.priceChange, isNull);
    });
  });

  group('resubscribe', () {
    test('free times: teacher, plan and weekly pattern are kept', () async {
      final t = _make(BillingStatus.expired);
      final offer = (await t.repo.getRenewal()).resubscribe!;
      final draft = SubscribeDraft()..takenStarts = {_now};
      final kept = prefillResubscribe(draft, offer);
      expect(kept, isTrue);
      expect(draft.teacherId, 'teacher-1');
      expect(draft.selection!.planId, 'plan-steady');
      expect(draft.pattern!.slots, hasLength(2));
      expect(draft.takenStarts, isEmpty);
    });

    test(
      'times no longer free: the teacher stays, the pattern is empty',
      () async {
        final t = _make(BillingStatus.expired)..data.patternFree = false;
        final offer = (await t.repo.getRenewal()).resubscribe!;
        final draft = SubscribeDraft();
        final kept = prefillResubscribe(draft, offer);
        expect(kept, isFalse);
        expect(draft.teacherId, 'teacher-1');
        expect(draft.pattern, isNull);
      },
    );
  });
}

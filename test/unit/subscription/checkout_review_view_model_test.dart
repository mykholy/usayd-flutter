import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/api_contract.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/checkout_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/checkout_review_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

class _Clock implements Clock {
  _Clock(this.now);

  DateTime now;

  @override
  DateTime nowUtc() => now;
}

const _text = LocalizedText(ar: 'x', en: 'x');

class _Repo implements SubscriptionRepository {
  _Repo(this.clock);

  final _Clock clock;
  final holdKeys = <String>[];
  final quoteKeys = <String>[];
  final released = <String>[];

  Failure? holdFails;
  Set<DateTime> taken = {};
  int total = 34900;
  bool autoRenews = true;
  var _n = 0;

  @override
  Future<SeriesHold> holdSeries({
    required String planId,
    required PlanTerm term,
    required String teacherId,
    required List<DateTime> startsUtc,
    required String idempotencyKey,
    String? learnerId,
  }) async {
    holdKeys.add(idempotencyKey);
    final f = holdFails;
    if (f != null) {
      holdFails = null;
      throw f;
    }
    final gone = [
      for (final s in startsUtc)
        if (taken.contains(s)) s,
    ];
    return SeriesHold(
      id: 'h${++_n}',
      expiresAtUtc: clock.now.add(const Duration(minutes: 10)),
      held: [
        for (final s in startsUtc)
          if (!gone.contains(s)) s,
      ],
      taken: gone,
    );
  }

  @override
  Future<void> releaseHold(String holdId) async => released.add(holdId);

  @override
  Future<CheckoutQuote> requestQuote({
    required String holdId,
    required String idempotencyKey,
  }) async {
    quoteKeys.add(idempotencyKey);
    return CheckoutQuote(
      id: 'q${++_n}',
      holdId: holdId,
      merchant: _text,
      currency: 'SAR',
      subtotalMinor: total,
      taxMinor: 4552,
      totalMinor: total,
      expiresAtUtc: clock.now.add(const Duration(minutes: 15)),
      renewalExplain: _text,
      terms: _text,
      refundSummary: _text,
      autoRenews: autoRenews,
    );
  }

  @override
  Future<TeacherAvailability> getAvailability({
    required String teacherId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => throw UnimplementedError();

  @override
  Future<PlanCatalog> getCatalog() => throw UnimplementedError();

  @override
  Future<void> joinWaitlist({String? planId}) => throw UnimplementedError();
}

final _t0 = DateTime.utc(2026, 12, 1, 12);
final _starts = [
  for (var i = 0; i < 4; i++) DateTime.utc(2026, 12, 7 + i * 7, 16),
];

(CheckoutReviewViewModel, _Repo, _Clock) _make() {
  final clock = _Clock(_t0);
  final repo = _Repo(clock);
  final draft = SubscribeDraft()
    ..selection = const SubscribeSelection(
      planId: 'plan-steady',
      term: PlanTerm.monthly,
    )
    ..teacherId = 't1'
    ..lessons = [
      for (var i = 0; i < _starts.length; i++)
        PlannedLesson(
          index: i,
          startUtc: _starts[i],
          learnerLocal: _starts[i],
          teacherLocal: _starts[i],
        ),
    ];
  return (
    CheckoutReviewViewModel(repository: repo, clock: clock, draft: draft),
    repo,
    clock,
  );
}

void main() {
  tzdata.initializeTimeZones();

  test('a payment keeps the held times until it ends unpaid', () async {
    final (vm, repo, _) = _make();
    await vm.start();
    vm.handOver();
    await vm.leave();
    expect(repo.released, isEmpty);
    vm.takeBack();
    await vm.leave();
    expect(repo.released, hasLength(1));
  });

  test('holds every time, then shows the quote', () async {
    final (vm, _, _) = _make();
    await vm.start();
    expect(vm.phase.state.data, CheckoutPhase.held);
    expect(vm.hold.state.data!.held, hasLength(4));
    expect(vm.quote.state.data!.totalMinor, 34900);
    expect(vm.remaining(), const Duration(minutes: 10));
  });

  test('a partial hold lists the times that were taken', () async {
    final (vm, repo, _) = _make();
    repo.taken = {_starts[1]};
    await vm.start();
    expect(vm.phase.state.data, CheckoutPhase.partial);
    expect(vm.hold.state.data!.taken, [_starts[1]]);
    expect(vm.hold.state.data!.held, hasLength(3));
    expect(vm.quote.state.data, isNull); // no quote until it is whole
  });

  test('each server error has its own state', () async {
    for (final (code, status, phase) in [
      ('SLOT_TAKEN', 409, CheckoutPhase.taken),
      ('PLAN_NOT_SOLD', 422, CheckoutPhase.notSold),
      ('TOO_MANY_ATTEMPTS', 429, CheckoutPhase.tooMany),
      ('SERVER_ERROR', 500, CheckoutPhase.failed),
    ]) {
      final (vm, repo, _) = _make();
      repo.holdFails = Failure(code, code: status);
      await vm.start();
      expect(vm.phase.state.data, phase, reason: code);
    }
  });

  test('the hold runs out, and Hold again re-holds the same times', () async {
    final (vm, repo, clock) = _make();
    await vm.start();
    clock.now = _t0.add(const Duration(minutes: 11));
    vm.tick();
    expect(vm.phase.state.data, CheckoutPhase.expired);
    expect(vm.remaining(), Duration.zero);

    await vm.holdAgain();
    expect(vm.phase.state.data, CheckoutPhase.held);
    expect(vm.hold.state.data!.held, _starts);
    expect(repo.holdKeys.toSet(), hasLength(2)); // a new logical action

    // …and when a time is gone by then, the learner goes back to pick.
    clock.now = _t0.add(const Duration(minutes: 30));
    repo.taken = {_starts[0]};
    await vm.holdAgain();
    expect(vm.phase.state.data, CheckoutPhase.partial);
  });

  test('a polite warning once, with one minute left', () async {
    final (vm, _, clock) = _make();
    await vm.start();
    clock.now = _t0.add(const Duration(minutes: 8));
    vm.tick();
    expect(vm.oneMinuteLeft.state.data, isFalse);
    clock.now = _t0.add(const Duration(minutes: 9, seconds: 5));
    vm.tick();
    expect(vm.oneMinuteLeft.state.data, isTrue);
    expect(vm.phase.state.data, CheckoutPhase.held);
  });

  test('Pay needs both agreements while the plan renews', () async {
    final (vm, _, _) = _make();
    await vm.start();
    expect(vm.canPay, isFalse);
    vm.setTerms(agreed: true);
    expect(vm.canPay, isFalse); // renewal not agreed
    vm.setRenewal(agreed: true);
    expect(vm.canPay, isTrue);
    vm.setTerms(agreed: false);
    expect(vm.canPay, isFalse);
  });

  test('a plan that does not renew needs only the terms', () async {
    final (vm, repo, _) = _make();
    repo.autoRenews = false;
    await vm.start();
    vm.setTerms(agreed: true);
    expect(vm.canPay, isTrue);
  });

  test('an expired quote blocks Pay; the same total is accepted', () async {
    final (vm, _, clock) = _make();
    await vm.start();
    vm
      ..setTerms(agreed: true)
      ..setRenewal(agreed: true);
    clock.now = _t0.add(const Duration(minutes: 16)); // past the quote
    // The hold is longer in this case: refresh the clock-based hold first.
    vm.hold.onUpdateData(
      SeriesHold(
        id: 'h1',
        expiresAtUtc: _t0.add(const Duration(hours: 1)),
        held: _starts,
      ),
    );
    vm.tick();
    expect(vm.quoteExpired.state.data, isTrue);
    expect(vm.canPay, isFalse);

    await vm.refreshQuote();
    expect(vm.quoteExpired.state.data, isFalse);
    expect(vm.totalChanged.state.data, isFalse);
    expect(vm.canPay, isTrue);
  });

  test('a new quote with another total asks for a new confirmation', () async {
    final (vm, repo, _) = _make();
    await vm.start();
    vm
      ..setTerms(agreed: true)
      ..setRenewal(agreed: true);
    repo.total = 35900;
    await vm.refreshQuote();
    expect(vm.totalChanged.state.data, isTrue);
    expect(vm.agreedTerms.state.data, isFalse);
    expect(vm.canPay, isFalse);

    vm
      ..confirmChange()
      ..setTerms(agreed: true)
      ..setRenewal(agreed: true);
    expect(vm.canPay, isTrue);
    expect(vm.quote.state.data!.totalMinor, 35900);
  });

  test('a retry after a failure sends the same Idempotency-Key', () async {
    final (vm, repo, _) = _make();
    repo.holdFails = const Failure('SERVER_ERROR', code: 500);
    await vm.start();
    expect(vm.phase.state.data, CheckoutPhase.failed);
    await vm.start();
    expect(vm.phase.state.data, CheckoutPhase.held);
    expect(repo.holdKeys, hasLength(2));
    expect(repo.holdKeys[0], repo.holdKeys[1]);
  });

  test('leaving checkout gives the times back', () async {
    final (vm, repo, _) = _make();
    await vm.start();
    await vm.leave();
    expect(repo.released, ['h1']);
    expect(vm.hold.state.data, isNull);
  });
}

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/checkout_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/checkout_phase.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

export 'package:usayd_flutter/features/subscription/presentation/view_models/checkout_phase.dart';

/// USYD-776 · hold the chosen times, show the server's quote and gate Pay on
/// the learner's agreement. The app never assumes a hold length or a total:
/// it reads the expiry and the numbers the server returns, and every write
/// carries an Idempotency-Key that a retry reuses.
class CheckoutReviewViewModel {
  CheckoutReviewViewModel({
    required SubscriptionRepository repository,
    required Clock clock,
    required SubscribeDraft draft,
  }) : _repository = repository,
       _clock = clock,
       _draft = draft;

  /// A polite warning is announced when this much is left.
  static const warnAt = Duration(minutes: 1);

  final SubscriptionRepository _repository;
  final Clock _clock;
  final SubscribeDraft _draft;
  bool _isDisposed = false;

  /// A payment owns the held times: leaving must not give them back.
  bool _handedOver = false;

  void handOver() => _handedOver = true;

  /// The payment ended without paying: the times are the learner's again.
  void takeBack() => _handedOver = false;

  String _holdKey = newIdempotencyKey();
  String _quoteKey = newIdempotencyKey();

  final GenericCubit<CheckoutPhase> phase = GenericCubit(CheckoutPhase.holding);
  final GenericCubit<SeriesHold?> hold = GenericCubit(null);
  final GenericCubit<CheckoutQuote?> quote = GenericCubit(null);

  /// The last quote ran out: a new one is needed.
  final GenericCubit<bool> quoteExpired = GenericCubit(false);

  /// A new quote has a different total: the learner confirms it again.
  final GenericCubit<bool> totalChanged = GenericCubit(false);

  /// The learner agrees to the terms, and to renewal when the plan renews.
  final GenericCubit<bool> agreedTerms = GenericCubit(false);
  final GenericCubit<bool> agreedRenewal = GenericCubit(false);

  /// [canPay], kept as a cubit so the Pay button follows every change.
  final GenericCubit<bool> ready = GenericCubit(false);

  /// Set once when [warnAt] is reached, so the screen reader says it once.
  final GenericCubit<bool> oneMinuteLeft = GenericCubit(false);

  /// What the last failed call said (for the retry note).
  Failure? lastFailure;

  List<DateTime> get _starts => [for (final l in _draft.lessons) l.startUtc];

  /// Time left on the hold, never negative; null before there is a hold.
  Duration? remaining() {
    final h = hold.state.data;
    if (h == null) return null;
    final left = h.expiresAtUtc.difference(_clock.nowUtc());
    return left.isNegative ? Duration.zero : left;
  }

  /// Keeps the chosen times, then asks for the quote.
  Future<void> start() async {
    final selection = _draft.selection;
    final teacher = _draft.teacherId;
    if (selection == null || teacher == null || _starts.isEmpty) {
      phase.onUpdateData(CheckoutPhase.failed);
      return;
    }
    phase.onUpdateData(CheckoutPhase.holding);
    try {
      final held = await _repository.holdSeries(
        planId: selection.planId,
        term: selection.term,
        teacherId: teacher,
        startsUtc: _starts,
        idempotencyKey: _holdKey,
        learnerId: _draft.forChild.state.data?.id,
      );
      hold.onUpdateData(held);
      oneMinuteLeft.onUpdateData(false);
      _draft.takenStarts = {for (final t in held.taken) t.toUtc()};
      if (held.isPartial) {
        phase.onUpdateData(CheckoutPhase.partial);
        return;
      }
      phase.onUpdateData(CheckoutPhase.held);
      await refreshQuote();
      _sync();
    } on Failure catch (f) {
      lastFailure = f;
      phase.onUpdateData(_phaseFor(f));
      if (f.errorMessage == 'SLOT_TAKEN') {
        _draft.takenStarts = {for (final s in _starts) s.toUtc()};
      }
    }
  }

  CheckoutPhase _phaseFor(Failure f) => switch (f.errorMessage) {
    'SLOT_TAKEN' => CheckoutPhase.taken,
    'PLAN_NOT_SOLD' => CheckoutPhase.notSold,
    'TOO_MANY_ATTEMPTS' => CheckoutPhase.tooMany,
    'CONSENT_REQUIRED' => CheckoutPhase.needsConsent,
    _ => CheckoutPhase.failed,
  };

  /// Asks for a quote. A new logical request (after the last one ran out)
  /// gets a new key; a retry of a failed one reuses it.
  Future<void> refreshQuote() async {
    final h = hold.state.data;
    if (h == null) return;
    final before = quote.state.data;
    try {
      final next = await _repository.requestQuote(
        holdId: h.id,
        idempotencyKey: _quoteKey,
      );
      _quoteKey = newIdempotencyKey();
      quote.onUpdateData(next);
      quoteExpired.onUpdateData(false);
      if (before != null && before.totalMinor != next.totalMinor) {
        // The price moved: say so, and ask again.
        totalChanged.onUpdateData(true);
        agreedTerms.onUpdateData(false);
        agreedRenewal.onUpdateData(false);
      }
    } on Failure catch (f) {
      lastFailure = f;
      if (f.errorMessage == 'HOLD_EXPIRED') {
        phase.onUpdateData(CheckoutPhase.expired);
      } else {
        phase.onUpdateData(_phaseFor(f));
      }
    }
    _sync();
  }

  /// Called every second by the screen: expiry of the hold and the quote,
  /// and the one-minute warning.
  void tick() {
    if (phase.state.data != CheckoutPhase.held) return;
    final left = remaining();
    if (left == null) return;
    if (left == Duration.zero) {
      phase.onUpdateData(CheckoutPhase.expired);
      _sync();
      return;
    }
    if (left <= warnAt && !oneMinuteLeft.state.data) {
      oneMinuteLeft.onUpdateData(true);
    }
    final q = quote.state.data;
    if (q != null && !_clock.nowUtc().isBefore(q.expiresAtUtc)) {
      quoteExpired.onUpdateData(true);
    }
    _sync();
  }

  /// “Hold again”: the same times, a new hold. If any is gone the phase
  /// becomes partial or taken and the learner returns to the schedule.
  Future<void> holdAgain() {
    _holdKey = newIdempotencyKey();
    hold.onUpdateData(null);
    quote.onUpdateData(null);
    totalChanged.onUpdateData(false);
    agreedTerms.onUpdateData(false);
    agreedRenewal.onUpdateData(false);
    return start();
  }

  void confirmChange() {
    totalChanged.onUpdateData(false);
    _sync();
  }

  void _sync() {
    if (!_isDisposed) ready.onUpdateData(canPay);
  }

  void setTerms({required bool agreed}) {
    agreedTerms.onUpdateData(agreed);
    _sync();
  }

  void setRenewal({required bool agreed}) {
    agreedRenewal.onUpdateData(agreed);
    _sync();
  }

  /// Pay is allowed only with a live hold, a live quote whose total the
  /// learner has seen, and every agreement given. Offline is checked by the
  /// screen.
  bool get canPay {
    final q = quote.state.data;
    return phase.state.data == CheckoutPhase.held &&
        q != null &&
        !quoteExpired.state.data &&
        !totalChanged.state.data &&
        agreedTerms.state.data &&
        (!q.autoRenews || agreedRenewal.state.data);
  }

  /// Leaving checkout gives the times back. Best effort.
  Future<void> leave() async {
    final h = hold.state.data;
    // A partial hold keeps the times that are free while the learner picks
    // new ones for the rest.
    if (h == null || h.isPartial || _handedOver) return;
    hold.onUpdateData(null);
    try {
      await _repository.releaseHold(h.id);
    } on Failure {
      // The hold expires on its own.
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    for (final c in [
      phase,
      hold,
      quote,
      quoteExpired,
      totalChanged,
      agreedTerms,
      agreedRenewal,
      oneMinuteLeft,
      ready,
    ]) {
      c.close();
    }
  }
}

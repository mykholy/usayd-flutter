import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/renewal_repository.dart';

enum PriceChangePhase {
  ready,
  submitting,
  answered, // the server recorded the answer
  changed, // the price moved while the notice was open: read it again
  failed,
}

/// USYD-780 · UX-GLOB-007: answer a renewal price change. There is no
/// renewal at a new price without an answer (accept = new consent, or turn
/// renewal off). The answer is tied to the notice id; a retry of the same
/// answer reuses its Idempotency-Key, and a changed price (409
/// `PRICE_CHANGED`) re-reads the notice and needs a fresh answer.
class PriceChangeViewModel {
  PriceChangeViewModel({
    required RenewalRepository repository,
    required PriceChange notice,
    this.learnerId,
  }) : _repository = repository,
       notice = GenericCubit(notice);

  final RenewalRepository _repository;

  /// Whose subscription this is: a guardian's child, or null for one's own.
  final String? learnerId;
  bool _isDisposed = false;

  String _key = newIdempotencyKey();
  String? _keyFor;

  final GenericCubit<PriceChange> notice;
  final GenericCubit<PriceChangePhase> phase = GenericCubit(
    PriceChangePhase.ready,
  );

  /// The answer that went through.
  PriceAnswer? answered;
  Failure? lastFailure;

  Future<void> answer(PriceAnswer answer) async {
    final current = notice.state.data;
    if (phase.state.data != PriceChangePhase.ready) return;
    phase.onUpdateData(PriceChangePhase.submitting);
    final scope = '${current.id}/${answer.name}';
    if (_keyFor != scope) {
      _key = newIdempotencyKey();
      _keyFor = scope;
    }
    try {
      await _repository.answerPriceChange(
        noticeId: current.id,
        answer: answer,
        idempotencyKey: _key,
      );
      if (_isDisposed) return;
      answered = answer;
      phase.onUpdateData(PriceChangePhase.answered);
    } on Failure catch (f) {
      if (f.errorMessage == 'PRICE_CHANGED') {
        await _reread();
      } else {
        _fail(f);
      }
    }
  }

  Future<void> _reread() async {
    try {
      final state = await _repository.getRenewal(learnerId: learnerId);
      if (_isDisposed) return;
      final fresh = state.priceChange;
      if (fresh == null) {
        // Answered elsewhere: nothing is left to ask.
        phase.onUpdateData(PriceChangePhase.answered);
        return;
      }
      notice.onUpdateData(fresh);
      _keyFor = null;
      phase.onUpdateData(PriceChangePhase.changed);
    } on Failure catch (f) {
      _fail(f);
    }
  }

  /// The learner has read the new price.
  void acknowledgeChange() {
    if (phase.state.data == PriceChangePhase.changed) {
      phase.onUpdateData(PriceChangePhase.ready);
    }
  }

  /// After a failure: back to the choices; the same answer reuses its key.
  void retry() {
    if (phase.state.data == PriceChangePhase.failed) {
      phase.onUpdateData(PriceChangePhase.ready);
    }
  }

  void _fail(Failure f) {
    if (_isDisposed) return;
    lastFailure = f;
    phase.onUpdateData(PriceChangePhase.failed);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    notice.close();
    phase.close();
  }
}

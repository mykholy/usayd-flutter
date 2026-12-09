import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/lesson_change_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/repositories/lesson_change_repository.dart';

enum MakeupPhase {
  loading,
  ready, // slots shown
  expired, // the offer ran out
  submitting,
  booked, // a makeup lesson is booked with the returned credit
  kept, // the credit stays in the wallet
  failed,
}

/// USYD-781 · a makeup lesson after a teacher absence or a platform cancel
/// (USYD-153). The credit was already returned: the learner books a slot
/// with it, or keeps the credit. Every write carries an Idempotency-Key that
/// a retry reuses.
class MakeupViewModel {
  MakeupViewModel({
    required LessonChangeRepository repository,
    required this.offerId,
  }) : _repository = repository;

  final LessonChangeRepository _repository;
  final String offerId;
  bool _isDisposed = false;

  /// One key per chosen time, reused when the same time is retried.
  String _acceptKey = newIdempotencyKey();
  DateTime? _acceptKeyFor;
  final String _keepKey = newIdempotencyKey();

  final GenericCubit<MakeupPhase> phase = GenericCubit(MakeupPhase.loading);
  final GenericCubit<MakeupOffer?> offer = GenericCubit(null);
  final GenericCubit<DateTime?> selected = GenericCubit(null);
  final GenericCubit<DateTime?> bookedAt = GenericCubit(null);
  final GenericCubit<Set<DateTime>> taken = GenericCubit(const {});

  Failure? lastFailure;

  Future<void> start() async {
    phase.onUpdateData(MakeupPhase.loading);
    try {
      final o = await _repository.getMakeupOffer(offerId);
      if (_isDisposed) return;
      offer.onUpdateData(o);
      phase.onUpdateData(MakeupPhase.ready);
    } on Failure catch (f) {
      _handle(f);
    }
  }

  void select(DateTime slot) {
    if (phase.state.data == MakeupPhase.ready) selected.onUpdateData(slot);
  }

  Future<void> accept() async {
    final slot = selected.state.data;
    if (slot == null || phase.state.data != MakeupPhase.ready) return;
    phase.onUpdateData(MakeupPhase.submitting);
    if (_acceptKeyFor != slot) {
      _acceptKey = newIdempotencyKey();
      _acceptKeyFor = slot;
    }
    try {
      final at = await _repository.acceptMakeup(
        offerId: offerId,
        startUtc: slot,
        idempotencyKey: _acceptKey,
      );
      if (_isDisposed) return;
      bookedAt.onUpdateData(at);
      phase.onUpdateData(MakeupPhase.booked);
    } on Failure catch (f) {
      if (f.errorMessage == 'SLOT_TAKEN') {
        taken.onUpdateData({...taken.state.data, slot});
        selected.onUpdateData(null);
        await start();
      } else {
        _handle(f);
      }
    }
  }

  Future<void> keepCredit() async {
    if (phase.state.data != MakeupPhase.ready) return;
    phase.onUpdateData(MakeupPhase.submitting);
    try {
      await _repository.keepCredit(offerId: offerId, idempotencyKey: _keepKey);
      if (_isDisposed) return;
      phase.onUpdateData(MakeupPhase.kept);
    } on Failure catch (f) {
      _handle(f);
    }
  }

  /// After a failure: reload when there is no offer yet, otherwise back to
  /// the times (the same Idempotency-Keys are reused).
  Future<void> retry() async {
    if (phase.state.data != MakeupPhase.failed) return;
    if (offer.state.data == null) return start();
    phase.onUpdateData(MakeupPhase.ready);
  }

  void _handle(Failure f) {
    if (_isDisposed) return;
    lastFailure = f;
    phase.onUpdateData(
      f.errorMessage == 'OFFER_EXPIRED'
          ? MakeupPhase.expired
          : MakeupPhase.failed,
    );
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    phase.close();
    offer.close();
    selected.close();
    bookedAt.close();
    taken.close();
  }
}

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/lesson_change_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/repositories/lesson_change_repository.dart';

enum ReschedulePhase {
  loading,
  ready, // slots shown
  noRoom, // the teacher has no free time
  submitting,
  confirmed, // moved at once
  requested, // sent to the teacher; the lesson stays as it is
  failed,
}

/// USYD-781 · move a lesson to another time with the same teacher. The slots
/// and both zones are the server's. The original lesson stays booked until
/// the server confirms; when the teacher must approve, a request is sent
/// instead. A taken slot (409) reloads the times and marks it.
class RescheduleViewModel {
  RescheduleViewModel({
    required LessonChangeRepository repository,
    required Clock clock,
    required this.bookingId,
  }) : _repository = repository,
       _clock = clock;

  /// How far ahead the free times are asked for.
  static const horizon = Duration(days: 30);

  final LessonChangeRepository _repository;
  final Clock _clock;
  final String bookingId;
  bool _isDisposed = false;

  String _key = newIdempotencyKey();
  DateTime? _keyFor;

  final GenericCubit<ReschedulePhase> phase = GenericCubit(
    ReschedulePhase.loading,
  );
  final GenericCubit<SlotOptions?> options = GenericCubit(null);
  final GenericCubit<DateTime?> selected = GenericCubit(null);
  final GenericCubit<RescheduleResult?> result = GenericCubit(null);

  /// Times somebody else took while the learner was choosing.
  final GenericCubit<Set<DateTime>> taken = GenericCubit(const {});

  Failure? lastFailure;

  Future<void> start() async {
    phase.onUpdateData(ReschedulePhase.loading);
    try {
      final now = _clock.nowUtc();
      final o = await _repository.getRescheduleSlots(
        bookingId: bookingId,
        fromUtc: now,
        toUtc: now.add(horizon),
      );
      if (_isDisposed) return;
      options.onUpdateData(o);
      phase.onUpdateData(
        o.slots.isEmpty ? ReschedulePhase.noRoom : ReschedulePhase.ready,
      );
    } on Failure catch (f) {
      _fail(f);
    }
  }

  void select(DateTime slot) {
    if (phase.state.data != ReschedulePhase.ready) return;
    selected.onUpdateData(slot);
  }

  Future<void> confirm() async {
    final slot = selected.state.data;
    if (slot == null || phase.state.data != ReschedulePhase.ready) return;
    phase.onUpdateData(ReschedulePhase.submitting);
    if (_keyFor != slot) {
      _key = newIdempotencyKey();
      _keyFor = slot;
    }
    try {
      final r = await _repository.reschedule(
        bookingId: bookingId,
        newStartUtc: slot,
        idempotencyKey: _key,
      );
      if (_isDisposed) return;
      result.onUpdateData(r);
      phase.onUpdateData(
        r.confirmed ? ReschedulePhase.confirmed : ReschedulePhase.requested,
      );
    } on Failure catch (f) {
      if (f.errorMessage == 'SLOT_TAKEN') {
        taken.onUpdateData({...taken.state.data, slot});
        selected.onUpdateData(null);
        await start();
      } else {
        _fail(f);
      }
    }
  }

  /// After a failure: reload when there are no times yet, otherwise back to
  /// the chosen time (the same Idempotency-Key is reused).
  Future<void> retry() async {
    if (phase.state.data != ReschedulePhase.failed) return;
    if (options.state.data == null) return start();
    phase.onUpdateData(ReschedulePhase.ready);
  }

  void _fail(Failure f) {
    if (_isDisposed) return;
    lastFailure = f;
    phase.onUpdateData(ReschedulePhase.failed);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    phase.close();
    options.close();
    selected.close();
    result.close();
    taken.close();
  }
}

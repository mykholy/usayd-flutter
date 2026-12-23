import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/lesson_change_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/repositories/lesson_change_repository.dart';

enum CancelPhase {
  loading, // asking what cancelling would do
  ready, // the outcome is shown; the learner may confirm
  submitting,
  done, // cancelled; it cannot be undone
  outcomeChanged, // the server's outcome moved: confirm the new one
  failed,
}

/// USYD-781 · cancel a booked lesson. The server previews the outcome (the
/// credit comes back, or is used when late) and the learner confirms that
/// exact outcome. If it changed meanwhile, the new one is shown and must be
/// confirmed again. A retry reuses the Idempotency-Key, so a lesson is
/// never cancelled twice. The app never decides the window (O-02, D13).
class CancelLessonViewModel {
  CancelLessonViewModel({
    required LessonChangeRepository repository,
    required this.bookingId,
  }) : _repository = repository;

  final LessonChangeRepository _repository;
  final String bookingId;
  bool _isDisposed = false;

  String _key = newIdempotencyKey();
  String? _keyPreviewId;

  final GenericCubit<CancelPhase> phase = GenericCubit(CancelPhase.loading);
  final GenericCubit<CancelPreview?> preview = GenericCubit(null);
  final GenericCubit<CancelResult?> result = GenericCubit(null);

  /// What the last failed call said.
  Failure? lastFailure;

  Future<void> start() async {
    phase.onUpdateData(CancelPhase.loading);
    try {
      final p = await _repository.previewCancel(bookingId);
      if (_isDisposed) return;
      preview.onUpdateData(p);
      phase.onUpdateData(CancelPhase.ready);
    } on Failure catch (f) {
      _fail(f);
    }
  }

  /// The key follows the previewed outcome: a new preview is a new decision.
  String _keyFor(CancelPreview p) {
    if (_keyPreviewId != p.id) {
      _key = newIdempotencyKey();
      _keyPreviewId = p.id;
    }
    return _key;
  }

  Future<void> confirm() async {
    final p = preview.state.data;
    if (p == null) return;
    final ok = phase.state.data == CancelPhase.ready;
    if (!ok) return;
    phase.onUpdateData(CancelPhase.submitting);
    try {
      final r = await _repository.cancel(
        bookingId: bookingId,
        previewId: p.id,
        idempotencyKey: _keyFor(p),
      );
      if (_isDisposed) return;
      result.onUpdateData(r);
      phase.onUpdateData(CancelPhase.done);
    } on Failure catch (f) {
      if (f.errorMessage == 'OUTCOME_CHANGED') {
        await _reshow();
      } else {
        _fail(f);
      }
    }
  }

  Future<void> _reshow() async {
    try {
      final p = await _repository.previewCancel(bookingId);
      if (_isDisposed) return;
      preview.onUpdateData(p);
      // A new outcome is a new decision, whatever id the server gives it.
      _keyPreviewId = null;
      phase.onUpdateData(CancelPhase.outcomeChanged);
    } on Failure catch (f) {
      _fail(f);
    }
  }

  /// The learner has read the new outcome.
  void acknowledgeChange() {
    if (phase.state.data == CancelPhase.outcomeChanged) {
      phase.onUpdateData(CancelPhase.ready);
    }
  }

  /// Tries the same confirmation again (same key).
  Future<void> retry() async {
    if (preview.state.data == null) return start();
    phase.onUpdateData(CancelPhase.ready);
    await confirm();
  }

  void _fail(Failure f) {
    if (_isDisposed) return;
    lastFailure = f;
    phase.onUpdateData(CancelPhase.failed);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    phase.close();
    preview.close();
    result.close();
  }
}

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/renewal_repository.dart';

enum AutoRenewPhase {
  loading, // asking what the change would do
  ready, // the preview is shown; the learner may confirm
  submitting,
  done,
  changed, // the server's text or price moved: read and confirm again
  failed,
}

/// USYD-780 · turn auto-renew off (the end-of-term consequences) or on
/// (consent again at the current price). The learner confirms exactly what
/// the server previewed. The switch moves only after the server confirms,
/// never before. A retry reuses the Idempotency-Key; a changed preview is a
/// new decision with a new key.
class AutoRenewViewModel {
  AutoRenewViewModel({
    required RenewalRepository repository,
    required this.subscriptionId,
    required this.enable,
    this.learnerId,
  }) : _repository = repository;

  final RenewalRepository _repository;
  final String subscriptionId;
  final bool enable;

  /// Whose subscription this is: a guardian's child, or null for one's own.
  final String? learnerId;
  bool _isDisposed = false;

  String _key = newIdempotencyKey();
  String? _keyPreviewId;

  final GenericCubit<AutoRenewPhase> phase = GenericCubit(
    AutoRenewPhase.loading,
  );
  final GenericCubit<AutoRenewPreview?> preview = GenericCubit(null);

  Failure? lastFailure;

  Future<void> start() async {
    phase.onUpdateData(AutoRenewPhase.loading);
    try {
      final p = await _repository.previewAutoRenew(
        enable: enable,
        learnerId: learnerId,
      );
      if (_isDisposed) return;
      preview.onUpdateData(p);
      phase.onUpdateData(AutoRenewPhase.ready);
    } on Failure catch (f) {
      _fail(f);
    }
  }

  String _keyFor(AutoRenewPreview p) {
    if (_keyPreviewId != p.id) {
      _key = newIdempotencyKey();
      _keyPreviewId = p.id;
    }
    return _key;
  }

  Future<void> confirm() async {
    final p = preview.state.data;
    if (p == null || phase.state.data != AutoRenewPhase.ready) return;
    phase.onUpdateData(AutoRenewPhase.submitting);
    try {
      await _repository.setAutoRenew(
        subscriptionId: subscriptionId,
        previewId: p.id,
        enable: enable,
        idempotencyKey: _keyFor(p),
      );
      if (_isDisposed) return;
      phase.onUpdateData(AutoRenewPhase.done);
    } on Failure catch (f) {
      if (f.errorMessage == 'PREVIEW_CHANGED') {
        await _reshow();
      } else {
        _fail(f);
      }
    }
  }

  Future<void> _reshow() async {
    try {
      final p = await _repository.previewAutoRenew(
        enable: enable,
        learnerId: learnerId,
      );
      if (_isDisposed) return;
      preview.onUpdateData(p);
      // A new preview is a new decision, whatever id the server gives it.
      _keyPreviewId = null;
      phase.onUpdateData(AutoRenewPhase.changed);
    } on Failure catch (f) {
      _fail(f);
    }
  }

  /// The learner has read the new preview.
  void acknowledgeChange() {
    if (phase.state.data == AutoRenewPhase.changed) {
      phase.onUpdateData(AutoRenewPhase.ready);
    }
  }

  /// Tries the same confirmation again (same key).
  Future<void> retry() async {
    if (preview.state.data == null) return start();
    phase.onUpdateData(AutoRenewPhase.ready);
    await confirm();
  }

  void _fail(Failure f) {
    if (_isDisposed) return;
    lastFailure = f;
    phase.onUpdateData(AutoRenewPhase.failed);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    phase.close();
    preview.close();
  }
}

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/refund_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/refund_repository.dart';

enum RefundPhase {
  loading, // asking the server about this payment
  choose, // reasons and a note
  previewing,
  review, // the server's preview; the learner may confirm
  submitting,
  changed, // the preview moved: read it again
  done, // the request was made
  tracking, // a request already exists: show where it is
  notEligible, // the server says no, with its reason
  guardianOnly, // a child: only the guardian asks
  failed,
}

/// USYD-782 · ask for a refund on one payment. The server says whether the
/// payment is eligible, offers the reasons, previews what would happen and
/// takes the request; the app adds up nothing. One open request per payment:
/// a second ask shows the first. A retry of the same decision reuses its
/// Idempotency-Key; a different reason, note or preview is a new decision.
class RefundViewModel {
  RefundViewModel({
    required RefundRepository repository,
    required this.paymentId,
    this.learnerId,
  }) : _repository = repository;

  final RefundRepository _repository;
  final String paymentId;

  /// Whose subscription this is: a guardian's child, or null for one's own.
  final String? learnerId;
  bool _isDisposed = false;

  String _key = newIdempotencyKey();
  String? _keyFor;

  final GenericCubit<RefundPhase> phase = GenericCubit(RefundPhase.loading);
  final GenericCubit<RefundForm?> form = GenericCubit(null);
  final GenericCubit<RefundPreview?> preview = GenericCubit(null);
  final GenericCubit<RefundRequest?> request = GenericCubit(null);

  String? reasonId;
  String note = '';
  Failure? lastFailure;

  Future<void> start() async {
    phase.onUpdateData(RefundPhase.loading);
    try {
      final refunds = await _repository.getRefunds(learnerId: learnerId);
      final f = await _repository.getRefundForm(paymentId);
      if (_isDisposed) return;
      form.onUpdateData(f);
      final existing = refunds.where((r) => r.paymentId == paymentId);
      if (existing.isNotEmpty) {
        request.onUpdateData(existing.first);
        phase.onUpdateData(RefundPhase.tracking);
      } else if (f.guardianOnly) {
        phase.onUpdateData(RefundPhase.guardianOnly);
      } else if (!f.eligible) {
        phase.onUpdateData(RefundPhase.notEligible);
      } else {
        phase.onUpdateData(RefundPhase.choose);
      }
    } on Failure catch (f) {
      _fail(f);
    }
  }

  /// A reason is part of the decision: the key follows it.
  void pick(String id) => reasonId = id;

  void write(String text) => note = text;

  bool get canPreview =>
      reasonId != null && phase.state.data == RefundPhase.choose;

  Future<void> showPreview() async {
    if (!canPreview) return;
    phase.onUpdateData(RefundPhase.previewing);
    await _preview(RefundPhase.review);
  }

  Future<void> _preview(RefundPhase next) async {
    try {
      final p = await _repository.previewRefund(
        paymentId: paymentId,
        reasonId: reasonId!,
        note: _noteOrNull,
      );
      if (_isDisposed) return;
      preview.onUpdateData(p);
      phase.onUpdateData(next);
    } on Failure catch (f) {
      _fail(f);
    }
  }

  String? get _noteOrNull => note.trim().isEmpty ? null : note.trim();

  /// Back from the review to change the reason or the note.
  void edit() {
    if (phase.state.data == RefundPhase.review) {
      phase.onUpdateData(RefundPhase.choose);
    }
  }

  String _keyForDecision(RefundPreview p) {
    final decision = '${p.id}|$reasonId|${_noteOrNull ?? ''}';
    if (_keyFor != decision) {
      _key = newIdempotencyKey();
      _keyFor = decision;
    }
    return _key;
  }

  Future<void> confirm() async {
    final p = preview.state.data;
    if (p == null || phase.state.data != RefundPhase.review) return;
    phase.onUpdateData(RefundPhase.submitting);
    try {
      final r = await _repository.requestRefund(
        paymentId: paymentId,
        previewId: p.id,
        reasonId: reasonId!,
        note: _noteOrNull,
        idempotencyKey: _keyForDecision(p),
      );
      if (_isDisposed) return;
      request.onUpdateData(r);
      phase.onUpdateData(RefundPhase.done);
    } on Failure catch (f) {
      switch (f.errorMessage) {
        case 'PREVIEW_CHANGED':
          // A new preview is a new decision, whatever id the server gives it.
          _keyFor = null;
          await _preview(RefundPhase.changed);
        case 'ALREADY_REQUESTED':
          await _showExisting();
        default:
          _fail(f);
      }
    }
  }

  Future<void> _showExisting() async {
    try {
      final refunds = await _repository.getRefunds(learnerId: learnerId);
      if (_isDisposed) return;
      final existing = refunds.where((r) => r.paymentId == paymentId);
      if (existing.isEmpty) {
        phase.onUpdateData(RefundPhase.failed);
        return;
      }
      request.onUpdateData(existing.first);
      phase.onUpdateData(RefundPhase.tracking);
    } on Failure catch (f) {
      _fail(f);
    }
  }

  /// The learner has read the new preview.
  void acknowledgeChange() {
    if (phase.state.data == RefundPhase.changed) {
      phase.onUpdateData(RefundPhase.review);
    }
  }

  /// Tries again: the same confirmation (same key), or the start.
  Future<void> retry() async {
    if (form.state.data == null) return start();
    if (preview.state.data == null) {
      phase.onUpdateData(RefundPhase.choose);
      return;
    }
    phase.onUpdateData(RefundPhase.review);
    await confirm();
  }

  void _fail(Failure f) {
    if (_isDisposed) return;
    lastFailure = f;
    phase.onUpdateData(RefundPhase.failed);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    phase.close();
    form.close();
    preview.close();
    request.close();
  }
}

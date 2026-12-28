import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/consultation_repository.dart';

/// UX-MOBILE-019 · the learner's own consultations, newest first.
class ConsultationMineViewModel {
  ConsultationMineViewModel({required ConsultationRepository repository})
    : _repository = repository;

  final ConsultationRepository _repository;
  bool _isDisposed = false;

  /// One key per booking, so a retry is the same request.
  final _keys = <String, String>{};

  final GenericCubit<List<Consultation>?> items = GenericCubit(null);
  final GenericCubit<bool> cancelling = GenericCubit(false);

  Future<void> load() => items.load(_repository.mine);

  /// False when the server did not cancel; the list is read again when the
  /// booking moved on in the meantime. Null when another cancel is still in
  /// flight, so there is nothing to report.
  Future<bool?> cancel(String consultationId) async {
    if (cancelling.state.data) return null;
    cancelling.onUpdateData(true);
    try {
      await _repository.cancel(
        consultationId: consultationId,
        idempotencyKey: _keys.putIfAbsent(consultationId, newIdempotencyKey),
      );
      if (!_isDisposed) await load();
      return true;
    } on Failure catch (f) {
      if (!_isDisposed && f.kind == FailureKind.conflict) await load();
      return false;
    } finally {
      cancelling.onUpdateData(false);
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    items.close();
    cancelling.close();
  }
}

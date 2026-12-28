import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_request.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/teacher_consultation_repository.dart';

/// UX-MOBILE-009 · the consultation requests on the teacher's day.
class TeacherConsultationsViewModel {
  TeacherConsultationsViewModel({
    required TeacherConsultationRepository repository,
  }) : _repository = repository;

  final TeacherConsultationRepository _repository;
  bool _isDisposed = false;

  /// One key per booking and answer, so a retry is the same request.
  final _keys = <String, String>{};

  final GenericCubit<List<ConsultationRequest>?> items = GenericCubit(null);
  final GenericCubit<bool> deciding = GenericCubit(false);

  Future<void> load() => items.load(_repository.requests);

  /// False when the server did not record the answer; the list is read again
  /// when the request moved on in the meantime. Null when another answer is
  /// still in flight, so there is nothing to report.
  Future<bool?> decide(String id, {required bool accept}) async {
    if (deciding.state.data) return null;
    deciding.onUpdateData(true);
    try {
      final key = _keys.putIfAbsent('$id/$accept', newIdempotencyKey);
      accept
          ? await _repository.accept(id: id, idempotencyKey: key)
          : await _repository.decline(id: id, idempotencyKey: key);
      if (!_isDisposed) await load();
      return true;
    } on Failure catch (f) {
      if (!_isDisposed && f.kind == FailureKind.conflict) await load();
      return false;
    } finally {
      deciding.onUpdateData(false);
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    items.close();
    deciding.close();
  }
}

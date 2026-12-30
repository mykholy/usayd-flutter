import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../../core/common/idempotency_key.dart';
import '../../../../core/common/models/failure.dart';
import '../../domain/repositories/privacy_repository.dart';

/// Data requests (USYD-760). A retry of one request reuses its key.
class PrivacyViewModel {
  PrivacyViewModel({required PrivacyRepository repository})
    : _repository = repository;

  final PrivacyRepository _repository;
  final _keys = <DataRequestKind, String>{};
  final _sending = <DataRequestKind>{};
  bool _isDisposed = false;

  final GenericCubit<Set<DataRequestKind>?> pending = GenericCubit(null);

  Future<void> load() => pending.load(_repository.pending);

  /// False when the request was not received.
  Future<bool> request(DataRequestKind kind) async {
    final now = pending.state.data;
    if (now == null || now.contains(kind) || !_sending.add(kind)) return true;
    try {
      await _repository.request(
        kind,
        idempotencyKey: _keys[kind] ??= newIdempotencyKey(),
      );
      if (!_isDisposed) {
        pending.onUpdateData({...?pending.state.data, kind});
      }
      return true;
    } on Failure {
      return false;
    } finally {
      _sending.remove(kind);
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    pending.close();
  }
}

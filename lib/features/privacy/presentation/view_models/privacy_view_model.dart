import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../../core/common/idempotency_key.dart';
import '../../../../core/common/models/failure.dart';
import '../../../guardian/domain/entities/guardian_entities.dart';
import '../../../guardian/domain/repositories/guardian_repository.dart';
import '../../domain/repositories/privacy_repository.dart';

/// Data requests and, for a minor, where the guardian's consent stands
/// (USYD-760). A retry of one request reuses its key.
class PrivacyViewModel {
  PrivacyViewModel({
    required PrivacyRepository repository,
    required GuardianRepository guardian,
  }) : _repository = repository,
       _guardian = guardian;

  final PrivacyRepository _repository;
  final GuardianRepository _guardian;
  final _keys = <DataRequestKind, String>{};
  final _sending = <DataRequestKind>{};
  bool _isDisposed = false;

  final GenericCubit<Set<DataRequestKind>?> pending = GenericCubit(null);

  final GenericCubit<GuardianAskStatus?> consent = GenericCubit(null);

  Future<void> load() => pending.load(_repository.pending);

  Future<void> loadConsent() =>
      consent.load(() async => (await _guardian.getMyGuardianAsk()).status);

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
    consent.close();
  }
}

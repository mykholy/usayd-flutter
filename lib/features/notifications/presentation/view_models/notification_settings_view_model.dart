import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../../core/common/idempotency_key.dart';
import '../../domain/entities/notification_settings.dart';
import '../../domain/repositories/notification_settings_repository.dart';

/// The preferences form (USYD-760). Nothing is sent until Save. A retry of
/// the same choices reuses the idempotency key; a change gets a new one.
class NotificationSettingsViewModel {
  NotificationSettingsViewModel({
    required NotificationSettingsRepository repository,
  }) : _repository = repository;

  final NotificationSettingsRepository _repository;
  bool _isDisposed = false;
  String _key = newIdempotencyKey();

  final GenericCubit<NotificationSettingsForm?> form = GenericCubit(null);
  final GenericCubit<NotificationSettings?> selection = GenericCubit(null);

  /// True once the current choices are saved.
  final GenericCubit<bool?> saved = GenericCubit(null);

  Future<void> load() async {
    final loaded = await form.load(_repository.load);
    if (loaded && !_isDisposed) {
      selection.onUpdateData(form.state.data!.settings);
    }
  }

  void update(NotificationSettings next) {
    if (saved.state is GenericLoadingState) return;
    _key = newIdempotencyKey();
    selection.onUpdateData(next);
    saved.onUpdateData(null);
  }

  Future<void> save() async {
    final s = selection.state.data;
    if (s == null || !s.quietHours.valid) return;
    if (saved.state is GenericLoadingState) return;
    await saved.load(() async {
      await _repository.save(s, idempotencyKey: _key);
      return true;
    });
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    form.close();
    selection.close();
    saved.close();
  }
}

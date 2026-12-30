import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/notification_settings.dart';
import '../../domain/repositories/notification_settings_repository.dart';
import '../datasources/notification_settings_remote_data_source.dart';

/// [NotificationSettingsRepository] backed by its remote data source.
class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  const NotificationSettingsRepositoryImpl(this._remote);

  final NotificationSettingsRemoteDataSource _remote;

  @override
  Future<NotificationSettingsForm> load() => guardFailure(_remote.load);

  @override
  Future<void> save(
    NotificationSettings settings, {
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.save(settings, idempotencyKey: idempotencyKey),
  );
}

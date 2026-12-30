import '../../../../core/common/models/failure.dart';
import '../../domain/entities/notification_settings.dart';

/// Remote side of the preferences (PROPOSED, USYD-760).
abstract interface class NotificationSettingsRemoteDataSource {
  Future<NotificationSettingsForm> load();

  Future<void> save(
    NotificationSettings settings, {
    required String idempotencyKey,
  });
}

/// Production binding until the endpoints are approved: every call fails with
/// `NOT_INTEGRATED`.
class PendingNotificationSettingsRemoteDataSource
    implements NotificationSettingsRemoteDataSource {
  const PendingNotificationSettingsRemoteDataSource();

  @override
  Future<NotificationSettingsForm> load() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> save(
    NotificationSettings settings, {
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());
}

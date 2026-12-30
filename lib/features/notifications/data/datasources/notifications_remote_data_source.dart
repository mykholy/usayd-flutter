import '../../../../core/common/models/failure.dart';
import '../../domain/entities/app_notification.dart';

/// Remote side of the inbox (PROPOSED: USYD-481, USYD-482).
abstract interface class NotificationsRemoteDataSource {
  Future<NotificationPage> list({String? cursor});

  Future<void> markRead(List<String> ids);

  Future<void> markAllRead();

  Future<void> dismiss(String id);
}

/// Production binding until the endpoints are approved: every call fails with
/// `NOT_INTEGRATED` (no fabricated data).
class PendingNotificationsRemoteDataSource
    implements NotificationsRemoteDataSource {
  const PendingNotificationsRemoteDataSource();

  @override
  Future<NotificationPage> list({String? cursor}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> markRead(List<String> ids) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> markAllRead() => Future.error(const Failure.notIntegrated());

  @override
  Future<void> dismiss(String id) =>
      Future.error(const Failure.notIntegrated());
}

import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';

/// [NotificationsRepository] backed by [NotificationsRemoteDataSource].
class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._remote);

  final NotificationsRemoteDataSource _remote;

  @override
  Future<NotificationPage> list({String? cursor}) =>
      guardFailure(() => _remote.list(cursor: cursor));

  @override
  Future<void> markRead(List<String> ids) =>
      guardFailure(() => _remote.markRead(ids));

  @override
  Future<void> markAllRead() => guardFailure(_remote.markAllRead);

  @override
  Future<void> dismiss(String id) => guardFailure(() => _remote.dismiss(id));
}

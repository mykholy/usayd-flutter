import '../../../../core/contracts/api_contract.dart';
import '../entities/app_notification.dart';

/// The signed-in user's notification inbox (USYD-760). Every operation is
/// PROPOSED; production has no inbox yet.
abstract interface class NotificationsRepository {
  /// A page, newest first: the latest, or the one [cursor] points at.
  @ProposedApi('USYD-481', 'get__api_v1_me_notifications')
  Future<NotificationPage> list({String? cursor});

  @ProposedApi('USYD-482', 'post__api_v1_me_notifications_read')
  Future<void> markRead(List<String> ids);

  /// Everything, including pages not loaded yet.
  @ProposedApi('USYD-482', 'post__api_v1_me_notifications_read')
  Future<void> markAllRead();

  /// Removes one from the inbox. No backend task has this operation yet.
  @ProposedApi('USYD-760', 'delete__api_v1_me_notifications_id')
  Future<void> dismiss(String id);
}

import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/common/models/failure.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/notification_rules.dart';
import '../../domain/repositories/notifications_repository.dart';

/// Who the count is for. A change reloads it.
typedef NotificationViewer = ({int userId, bool child, bool kids});

/// The one unread count behind every header bell.
class NotificationsBadge extends GenericCubit<int> {
  NotificationsBadge(this._repository) : super(0);

  final NotificationsRepository _repository;
  NotificationViewer? _viewer;

  /// First read for [viewer]. A failure leaves the badge hidden.
  Future<void> ensureLoaded(NotificationViewer viewer) async {
    if (_viewer == viewer) return;
    _viewer = viewer;
    onUpdateData(0);
    try {
      final page = await _repository.list();
      if (_viewer == viewer) show(page, viewer);
    } on Failure {
      if (_viewer == viewer) _viewer = null;
    }
  }

  /// The server's unread count, less what this viewer may not see.
  void show(NotificationPage page, NotificationViewer viewer) {
    _viewer = viewer;
    final shown = NotificationRules.visible(
      page.items,
      child: viewer.child,
      kids: viewer.kids,
    ).toSet();
    final hidden = page.items.where((n) => !n.read && !shown.contains(n));
    set(page.unreadCount - hidden.length);
  }

  void set(int count) => onUpdateData(count < 0 ? 0 : count);
}

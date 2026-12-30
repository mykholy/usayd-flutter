import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../../core/common/models/failure.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import 'notifications_badge.dart';

/// UX-LEARNER-030 · the inbox (USYD-760). Read and dismiss show at once and
/// are undone if the server refuses them.
class NotificationsViewModel {
  NotificationsViewModel({
    required NotificationsRepository repository,
    required NotificationsBadge badge,
  }) : _repository = repository,
       _badge = badge;

  final NotificationsRepository _repository;
  final NotificationsBadge _badge;
  bool _isDisposed = false;
  bool _loadingMore = false;

  final GenericCubit<NotificationPage?> page = GenericCubit(null);

  /// Null shows every category.
  final GenericCubit<NotificationCategory?> filter = GenericCubit(null);

  Future<void> load(NotificationViewer viewer) async {
    final loaded = await page.load(_repository.list);
    if (loaded && !_isDisposed) _badge.show(page.state.data!, viewer);
  }

  void selectFilter(NotificationCategory? value) => filter.onUpdateData(value);

  /// Appends the next page; false when it could not be read.
  Future<bool> loadMore() async {
    final cursor = page.state.data?.nextCursor;
    if (cursor == null || _loadingMore) return true;
    _loadingMore = true;
    try {
      final next = await _repository.list(cursor: cursor);
      final now = page.state.data;
      if (_isDisposed || now == null) return true;
      final have = {for (final n in now.items) n.id};
      _emit(
        items: [
          ...now.items,
          for (final n in next.items)
            if (!have.contains(n.id)) n,
        ],
        cursor: next.nextCursor,
      );
      return true;
    } on Failure {
      return false;
    } finally {
      _loadingMore = false;
    }
  }

  /// Opening one marks it read.
  Future<bool> open(AppNotification n) async {
    if (n.read) return true;
    _setRead({n.id}, read: true);
    _badge.set(_badge.state.data - 1);
    try {
      await _repository.markRead([n.id]);
      return true;
    } on Failure {
      _setRead({n.id}, read: false);
      _badge.set(_badge.state.data + 1);
      return false;
    }
  }

  Future<bool> markAllRead() async {
    final ids = {
      for (final n in page.state.data?.items ?? const <AppNotification>[])
        if (!n.read) n.id,
    };
    final before = _badge.state.data;
    _setRead(ids, read: true);
    _badge.set(0);
    try {
      await _repository.markAllRead();
      return true;
    } on Failure {
      _setRead(ids, read: false);
      _badge.set(before);
      return false;
    }
  }

  Future<bool> dismiss(AppNotification n) async {
    final items = page.state.data?.items ?? const <AppNotification>[];
    final at = items.indexWhere((e) => e.id == n.id);
    if (at < 0) return true;
    final removed = items[at];
    _emit(items: [...items]..removeAt(at));
    if (!removed.read) _badge.set(_badge.state.data - 1);
    try {
      await _repository.dismiss(n.id);
      return true;
    } on Failure {
      final now = [...?page.state.data?.items];
      now.insert(at.clamp(0, now.length), removed);
      _emit(items: now);
      if (!removed.read) _badge.set(_badge.state.data + 1);
      return false;
    }
  }

  void _setRead(Set<String> ids, {required bool read}) => _emit(
    items: [
      for (final n in page.state.data?.items ?? const <AppNotification>[])
        !ids.contains(n.id) ? n : n.withRead(read),
    ],
  );

  void _emit({required List<AppNotification> items, String? cursor = ''}) {
    final now = page.state.data;
    if (_isDisposed || now == null) return;
    page.onUpdateData(
      NotificationPage(
        items: items,
        unreadCount: now.unreadCount,
        nextCursor: cursor == '' ? now.nextCursor : cursor,
      ),
    );
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    page.close();
    filter.close();
  }
}

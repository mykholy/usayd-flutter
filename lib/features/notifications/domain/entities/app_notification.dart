import '../../../../core/contracts/api_contract.dart';

/// The centre's filter groups (USYD-760).
enum NotificationCategory { lessons, homework, messages, competitions, account }

/// Where a tap goes. The server names a kind and an id, never a route or a
/// URL: the app decides which screen that is.
enum NotificationTargetKind { none, lesson, report, chat, competition }

class NotificationTarget {
  const NotificationTarget(this.kind, [this.id]);

  const NotificationTarget.none() : this(NotificationTargetKind.none);

  final NotificationTargetKind kind;
  final String? id;
}

/// One entry of the in-app inbox (USYD-481; the fields are PROPOSED, the
/// response schema is not approved yet).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.createdUtc,
    this.read = false,
    this.target = const NotificationTarget.none(),
    this.money = false,
  });

  final String id;
  final NotificationCategory category;
  final LocalizedText title;
  final LocalizedText body;
  final DateTime createdUtc;
  final bool read;
  final NotificationTarget target;

  /// About a payment, renewal or refund. A child never sees it (USYD-783).
  final bool money;

  AppNotification withRead(bool value) => AppNotification(
    id: id,
    category: category,
    title: title,
    body: body,
    createdUtc: createdUtc,
    read: value,
    target: target,
    money: money,
  );
}

/// One page of the inbox, newest first.
class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.unreadCount,
    this.nextCursor,
  });

  final List<AppNotification> items;

  /// Unread across every page, for the bell.
  final int unreadCount;

  /// Opaque; null on the last page.
  final String? nextCursor;
}

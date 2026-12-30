import 'package:timezone/timezone.dart' as tz;

import 'entities/app_notification.dart';

/// The centre's two groups.
typedef NotificationGroups = ({
  List<AppNotification> today,
  List<AppNotification> earlier,
});

abstract final class NotificationRules {
  /// What this account may see. A child (Kids profile or limited mode) sees
  /// nothing about money; Kids mode also has no chat (USYD-31). The server
  /// authorizes; this is the second lock.
  static List<AppNotification> visible(
    Iterable<AppNotification> all, {
    required bool child,
    required bool kids,
  }) => [
    for (final n in all)
      if (!(child && n.money) &&
          !(kids && n.category == NotificationCategory.messages))
        n,
  ];

  static List<AppNotification> inCategory(
    Iterable<AppNotification> all,
    NotificationCategory? category,
  ) => [
    for (final n in all)
      if (category == null || n.category == category) n,
  ];

  /// Splits on the calendar day in the user's time zone, keeping the order.
  static NotificationGroups byDay(
    Iterable<AppNotification> all, {
    required DateTime nowUtc,
    required String zoneId,
  }) {
    final zone = tz.getLocation(zoneId);
    final now = tz.TZDateTime.from(nowUtc.toUtc(), zone);
    final startOfToday = tz.TZDateTime(zone, now.year, now.month, now.day);
    final today = <AppNotification>[];
    final earlier = <AppNotification>[];
    for (final n in all) {
      (n.createdUtc.isBefore(startOfToday) ? earlier : today).add(n);
    }
    return (today: today, earlier: earlier);
  }
}

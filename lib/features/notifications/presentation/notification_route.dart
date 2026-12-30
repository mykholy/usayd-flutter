import '../../../core/routing/app_route.dart';
import '../domain/entities/app_notification.dart';

/// The screen a notification opens, or null when there is none for this
/// account. Built from a kind and an id; the route guard still applies.
/// There is no learner report screen yet, so a report opens nothing.
String? notificationRoute(
  NotificationTarget target, {
  required bool teacher,
  required bool kids,
  required bool chat,
}) {
  final id = target.id;
  final hasId = id != null && RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(id);
  return switch (target.kind) {
    NotificationTargetKind.lesson when hasId => AppRoute.classroom(id),
    NotificationTargetKind.chat when hasId && chat && !kids =>
      AppRoute.chatThread(id),
    NotificationTargetKind.competition when !teacher && !kids =>
      AppRoute.competition,
    _ => null,
  };
}

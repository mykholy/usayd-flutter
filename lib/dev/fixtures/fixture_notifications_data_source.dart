import '../../core/contracts/api_contract.dart';
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart';
import '../../features/notifications/domain/entities/app_notification.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE inbox (dev flavor only). The texts are made up, carry no ayah text
/// and no prize, and are not approved copy.
class FixtureNotificationsDataSource implements NotificationsRemoteDataSource {
  FixtureNotificationsDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  static const pageSize = 4;

  final _read = <String>{};
  final _dismissed = <String>{};

  List<AppNotification> _all() {
    final now = time.clock.nowUtc();
    AppNotification n(
      String id,
      NotificationCategory category,
      DateTime at,
      (String, String) title,
      (String, String) body, {
      NotificationTarget target = const NotificationTarget.none(),
      bool read = false,
      bool money = false,
    }) => AppNotification(
      id: id,
      category: category,
      createdUtc: at,
      title: LocalizedText(ar: title.$1, en: title.$2),
      body: LocalizedText(ar: body.$1, en: body.$2),
      target: target,
      read: read || _read.contains(id),
      money: money,
    );

    return [
      n(
        'n1',
        NotificationCategory.lessons,
        now.subtract(const Duration(minutes: 5)),
        ('حصتك قربت', 'Your lesson is soon'),
        ('حصة اليوم مع معلمك.', 'Today’s lesson with your teacher.'),
        target: const NotificationTarget(
          NotificationTargetKind.lesson,
          'lesson-b1',
        ),
      ),
      n(
        'n2',
        NotificationCategory.messages,
        now.subtract(const Duration(minutes: 30)),
        ('رسالة من معلمك', 'A message from your teacher'),
        ('أرسل لك ملاحظة.', 'Sent you a note.'),
        target: const NotificationTarget(
          NotificationTargetKind.chat,
          'c-yousef',
        ),
      ),
      n(
        'n3',
        NotificationCategory.homework,
        now.subtract(const Duration(hours: 1)),
        ('واجب جديد', 'New homework'),
        ('راجع ورد هذا الأسبوع.', 'Review this week’s portion.'),
        target: const NotificationTarget(
          NotificationTargetKind.report,
          'lesson-a',
        ),
      ),
      n(
        'n4',
        NotificationCategory.account,
        time.dayUtc(-1, 12),
        ('تذكير بالتجديد', 'Renewal reminder'),
        ('اشتراكك يتجدد قريباً.', 'Your subscription renews soon.'),
        money: true,
      ),
      n(
        'n5',
        NotificationCategory.competitions,
        time.dayUtc(-2, 9),
        ('مسابقة الأسبوع', 'This week’s competition'),
        ('التسجيل مفتوح الآن.', 'Registration is open.'),
        target: const NotificationTarget(NotificationTargetKind.competition),
        read: true,
      ),
      n(
        'n6',
        NotificationCategory.account,
        time.dayUtc(-3, 10),
        ('تم تحديث حسابك', 'Your account was updated'),
        ('حُفظت تفضيلات اللغة.', 'Your language choice was saved.'),
        read: true,
      ),
    ].where((e) => !_dismissed.contains(e.id)).toList();
  }

  @override
  Future<NotificationPage> list({String? cursor}) => scenario.run(() {
    final all = _all();
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = start + pageSize;
    return NotificationPage(
      items: all.sublist(start.clamp(0, all.length), end.clamp(0, all.length)),
      unreadCount: all.where((n) => !n.read).length,
      nextCursor: end < all.length ? '$end' : null,
    );
  }, empty: () => const NotificationPage(items: [], unreadCount: 0));

  @override
  Future<void> markRead(List<String> ids) =>
      scenario.run(() => _read.addAll(ids));

  @override
  Future<void> markAllRead() =>
      scenario.run(() => _read.addAll(_all().map((n) => n.id)));

  @override
  Future<void> dismiss(String id) => scenario.run(() => _dismissed.add(id));
}

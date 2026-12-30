import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:usayd_flutter/core/contracts/api_contract.dart';
import 'package:usayd_flutter/features/notifications/domain/entities/app_notification.dart';
import 'package:usayd_flutter/features/notifications/domain/notification_rules.dart';

AppNotification note(
  String id, {
  NotificationCategory category = NotificationCategory.lessons,
  DateTime? at,
  bool money = false,
}) => AppNotification(
  id: id,
  category: category,
  title: const LocalizedText(ar: 'ع', en: 'e'),
  body: const LocalizedText(ar: 'ع', en: 'e'),
  createdUtc: at ?? DateTime.utc(2026, 12, 30),
  money: money,
);

List<String> ids(Iterable<AppNotification> all) => [for (final n in all) n.id];

void main() {
  setUpAll(tzdata.initializeTimeZones);

  final all = [
    note('lesson'),
    note('pay', category: NotificationCategory.account, money: true),
    note('chat', category: NotificationCategory.messages),
    note('account', category: NotificationCategory.account),
  ];

  test('an adult sees everything', () {
    expect(ids(NotificationRules.visible(all, child: false, kids: false)), [
      'lesson',
      'pay',
      'chat',
      'account',
    ]);
  });

  test('a minor in limited mode sees nothing about money', () {
    expect(ids(NotificationRules.visible(all, child: true, kids: false)), [
      'lesson',
      'chat',
      'account',
    ]);
  });

  test('Kids mode has no money and no chat', () {
    expect(ids(NotificationRules.visible(all, child: true, kids: true)), [
      'lesson',
      'account',
    ]);
  });

  test('a category filters; no category keeps all', () {
    expect(
      ids(NotificationRules.inCategory(all, NotificationCategory.account)),
      ['pay', 'account'],
    );
    expect(NotificationRules.inCategory(all, null), hasLength(4));
  });

  test('“Today” is the calendar day in the user’s zone', () {
    // 01:00 in Riyadh on 30 December is 22:00 UTC on the 29th.
    final groups = NotificationRules.byDay(
      [
        note('just-after', at: DateTime.utc(2026, 12, 29, 21)),
        note('just-before', at: DateTime.utc(2026, 12, 29, 20, 59)),
      ],
      nowUtc: DateTime.utc(2026, 12, 29, 22),
      zoneId: 'Asia/Riyadh',
    );
    expect(ids(groups.today), ['just-after']);
    expect(ids(groups.earlier), ['just-before']);
  });
}

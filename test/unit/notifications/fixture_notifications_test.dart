import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_notifications_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/notifications/data/repositories/notifications_repository_impl.dart';

void main() {
  late FixtureScenario scenario;
  late NotificationsRepositoryImpl repository;
  setUp(() {
    scenario = FixtureScenario();
    repository = NotificationsRepositoryImpl(
      FixtureNotificationsDataSource(
        scenario,
        const FixtureTime(SystemClock()),
      ),
    );
  });

  test('pages with a cursor, counting unread across pages', () async {
    final first = await repository.list();
    expect(first.items, hasLength(4));
    expect(first.unreadCount, 4);
    final second = await repository.list(cursor: first.nextCursor);
    expect(second.items.map((n) => n.id), ['n5', 'n6']);
    expect(second.nextCursor, isNull);
  });

  test('mark one, mark all and dismiss persist', () async {
    await repository.markRead(['n1']);
    expect((await repository.list()).unreadCount, 3);
    await repository.dismiss('n2');
    final page = await repository.list();
    expect(page.items.map((n) => n.id), isNot(contains('n2')));
    expect(page.unreadCount, 2);
    await repository.markAllRead();
    expect((await repository.list()).unreadCount, 0);
  });

  test('offline changes nothing', () async {
    scenario.value = FixtureState.offline;
    await expectLater(repository.markAllRead(), throwsA(isA<Failure>()));
    scenario.value = FixtureState.data;
    expect((await repository.list()).unreadCount, 4);
  });
}

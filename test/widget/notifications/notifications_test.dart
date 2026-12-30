import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/notifications/domain/entities/app_notification.dart';
import 'package:usayd_flutter/features/notifications/presentation/notification_route.dart';
import 'package:usayd_flutter/features/notifications/presentation/notifications_screen.dart';
import 'package:usayd_flutter/features/notifications/presentation/widgets/notifications_button.dart';

import '../../helpers/test_harness.dart';

final _bell = find.byType(NotificationsButton);
final _centre = find.byType(NotificationsScreen);
final _badge = find.byKey(const ValueKey('notifications-badge'));

String _badgeText(WidgetTester tester) => tester
    .widget<Text>(find.descendant(of: _badge, matching: find.byType(Text)))
    .data!;

Future<FixtureScenario> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  ThemeMode theme = ThemeMode.light,
}) async {
  await TestHarness.pumpApp(tester, locale: locale, themeMode: theme);
  await tester.tap(_bell);
  await tester.pumpAndSettle();
  expect(_centre, findsOneWidget);
  return sl<FixtureScenario>();
}

void main() {
  test('a target maps to a screen only when this account has one', () {
    String? go(
      NotificationTargetKind kind, {
      String? id = 'x-1',
      bool teacher = false,
      bool kids = false,
      bool chat = true,
    }) => notificationRoute(
      NotificationTarget(kind, id),
      teacher: teacher,
      kids: kids,
      chat: chat,
    );
    expect(go(NotificationTargetKind.lesson), '/lesson/x-1/classroom');
    expect(go(NotificationTargetKind.chat), '/messages/x-1');
    expect(go(NotificationTargetKind.competition), '/competition');
    expect(go(NotificationTargetKind.chat, kids: true), isNull);
    expect(go(NotificationTargetKind.chat, chat: false), isNull);
    expect(go(NotificationTargetKind.competition, teacher: true), isNull);
    expect(go(NotificationTargetKind.competition, kids: true), isNull);
    expect(go(NotificationTargetKind.report), isNull);
    expect(go(NotificationTargetKind.none), isNull);
    expect(go(NotificationTargetKind.lesson, id: null), isNull);
    // An id is never allowed to build another path.
    expect(go(NotificationTargetKind.lesson, id: '../web/x'), isNull);
  });

  testWidgets('the bell shows the unread count and opens the inbox', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    expect(_badgeText(tester), '4');
    await tester.tap(_bell);
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Your lesson is soon'), findsOneWidget);
    expect(find.text('New homework'), findsOneWidget);
  });

  testWidgets('with the flag off the bell opens Settings as before', (
    tester,
  ) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    expect(_bell, findsNothing);
    await tester.tap(find.bySemanticsLabel('Notifications & settings'));
    await tester.pumpAndSettle();
    expect(_centre, findsNothing);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('filters are readable on the ${theme.name} header', (
      tester,
    ) async {
      await _open(tester, theme: theme);
      final ink = tester.widget<Text>(find.text('Homework')).style!.color!;
      expect(ink.computeLuminance() < 0.5, theme == ThemeMode.light);
    });
  }

  testWidgets('a filter narrows the list', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Homework'));
    await tester.pumpAndSettle();
    expect(find.text('New homework'), findsOneWidget);
    expect(find.text('Your lesson is soon'), findsNothing);
  });

  testWidgets('a tap marks it read and follows its target', (tester) async {
    await _open(tester);
    await tester.tap(find.text('A message from your teacher'));
    await tester.pumpAndSettle();
    expect(_centre, findsNothing);
    await tester.popRoute();
    expect(find.byKey(const ValueKey('unread-n2')), findsNothing);
    expect(find.byKey(const ValueKey('unread-n1')), findsOneWidget);
  });

  testWidgets('mark all read clears the dots', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('unread-n1')), findsNothing);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('a refused mark all read is undone', (tester) async {
    final scenario = await _open(tester);
    scenario.value = FixtureState.offline;
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('unread-n1')), findsOneWidget);
    expect(find.text('That did not go through. Try again.'), findsOneWidget);
  });

  testWidgets('a swipe toward the start dismisses, in both directions', (
    tester,
  ) async {
    await _open(tester);
    await tester.drag(find.text('New homework'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('New homework'), findsNothing);
    expect(find.text('Your lesson is soon'), findsOneWidget);
  });

  testWidgets('in Arabic the swipe goes the other way', (tester) async {
    await _open(tester, locale: AppLocale.ar);
    await tester.drag(find.text('واجب جديد'), const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('واجب جديد'), findsNothing);
  });

  testWidgets('show more reads the next page', (tester) async {
    await _open(tester);
    expect(find.text('Your account was updated'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Show more'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    expect(find.text('Your account was updated'), findsOneWidget);
  });

  testWidgets('Kids mode: no money, no messages', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      mode: InterfaceMode.kids,
    );
    GoRouter.of(
      tester.element(find.byType(UsaydMobileScaffold).first),
    ).go('/notifications');
    await tester.pumpAndSettle();
    expect(find.text('Your lesson is soon'), findsOneWidget);
    expect(find.text('A message from your teacher'), findsNothing);
    expect(find.text('Renewal reminder'), findsNothing);
    expect(find.text('Messages'), findsNothing);
  });

  testWidgets('dark, Arabic, large text on a small phone does not overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = ScreenBreakpoint.compactPhone.physicalSize;
    tester.view.devicePixelRatio = ScreenBreakpoint.compactPhone.pixelRatio;
    addTearDown(tester.view.reset);
    await _open(tester, locale: AppLocale.ar, theme: ThemeMode.dark);
    expect(tester.takeException(), isNull);
  });
}

extension on WidgetTester {
  Future<void> popRoute() async {
    await binding.handlePopRoute();
    await pumpAndSettle();
  }
}

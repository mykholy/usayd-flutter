import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/app_info/store_launcher.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/app_status/data/datasources/app_status_local_store.dart';
import 'package:usayd_flutter/features/app_status/presentation/app_gate_screen.dart';
import 'package:usayd_flutter/features/app_status/presentation/cubits/app_gate_cubit.dart';

import '../helpers/test_harness.dart';

class _Store implements StoreLauncher {
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

/// USYD-755 on the whole app (sample status): the force update and
/// maintenance close every route, the optional update is a sheet that waits
/// for a good moment.
void main() {
  final gateScreen = find.byType(AppGateScreen);
  const play =
      'https://play.google.com/store/apps/details?id=academy.usayd.learner';

  Future<void> go(WidgetTester tester, String location) async {
    final from = gateScreen.evaluate().isNotEmpty
        ? gateScreen
        : find.byType(UsaydMobileScaffold).first;
    GoRouter.of(tester.element(from)).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> recheck(WidgetTester tester, AppStatusScenario scenario) async {
    sl<FixtureScenario>().appStatus = scenario;
    await sl<AppGateCubit>().check();
    await tester.pumpAndSettle();
  }

  for (final locale in AppLocale.values) {
    for (final mode in InterfaceMode.values) {
      final en = locale == AppLocale.en;
      testWidgets('${locale.name} · ${mode.name}: force update shows both '
          'versions and what is new', (tester) async {
        await TestHarness.pumpApp(
          tester,
          locale: locale,
          mode: mode,
          appStatus: AppStatusScenario.forceUpdate,
        );
        expect(gateScreen, findsOneWidget);
        expect(
          find.text(en ? 'Update to continue' : 'حدِّث التطبيق للمتابعة'),
          findsOneWidget,
        );
        expect(find.textContaining('1.3.0'), findsOneWidget);
        expect(find.textContaining('1.4.0'), findsOneWidget);
        expect(
          find.text(en ? 'What’s new' : 'الجديد في هذا الإصدار'),
          findsOneWidget,
        );
        expect(find.text(en ? 'Update now' : 'حدِّث الآن'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('${locale.name} · ${mode.name}: maintenance shows when it '
          'ends and a retry', (tester) async {
        await TestHarness.pumpApp(
          tester,
          locale: locale,
          mode: mode,
          appStatus: AppStatusScenario.maintenance,
        );
        expect(gateScreen, findsOneWidget);
        expect(
          find.text(en ? 'We’ll be back soon' : 'سنعود قريبًا'),
          findsOneWidget,
        );
        expect(
          find.textContaining(en ? 'Expected back by' : 'العودة المتوقعة'),
          findsOneWidget,
        );
        expect(find.byType(UsaydButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final status in [
    AppStatusScenario.forceUpdate,
    AppStatusScenario.maintenance,
    AppStatusScenario.optionalUpdate,
  ]) {
    for (final locale in AppLocale.values) {
      testWidgets('${status.name} · ${locale.name}: fits 360 px at text '
          '×2.0', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await TestHarness.pumpApp(
          tester,
          locale: locale,
          appStatus: status,
          breakpoint: ScreenBreakpoint.compactPhone,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  group('surface (USYD-790)', () {
    for (final status in [
      AppStatusScenario.forceUpdate,
      AppStatusScenario.maintenance,
    ]) {
      testWidgets('${status.name}: light is paper, not night', (tester) async {
        await TestHarness.pumpApp(tester, appStatus: status);
        expect(
          find.descendant(of: gateScreen, matching: find.byType(PaperSurface)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: gateScreen, matching: find.byType(NightSurface)),
          findsNothing,
        );
      });

      testWidgets('${status.name}: light Kids is paper too', (tester) async {
        await TestHarness.pumpApp(
          tester,
          appStatus: status,
          mode: InterfaceMode.kids,
        );
        expect(
          find.descendant(of: gateScreen, matching: find.byType(PaperSurface)),
          findsOneWidget,
        );
        expect(find.byType(NightSurface), findsNothing);
      });

      for (final night in [
        ('dark Pro', ThemeMode.dark, InterfaceMode.pro),
        ('dark Kids', ThemeMode.dark, InterfaceMode.kids),
      ]) {
        testWidgets('${status.name}: ${night.$1} stays night', (tester) async {
          await TestHarness.pumpApp(
            tester,
            appStatus: status,
            themeMode: night.$2,
            mode: night.$3,
          );
          expect(
            find.descendant(
              of: gateScreen,
              matching: find.byType(NightSurface),
            ),
            findsOneWidget,
          );
          expect(find.byType(PaperSurface), findsNothing);
        });
      }
    }
  });

  testWidgets('the gate holds against back and every route', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      appStatus: AppStatusScenario.forceUpdate,
    );
    expect(
      find.descendant(
        of: gateScreen,
        matching: find.byWidgetPredicate((w) => w is PopScope && !w.canPop),
      ),
      findsOneWidget,
      reason: 'Android back does not leave the gate',
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(gateScreen, findsOneWidget);
    for (final route in [
      AppRoute.home,
      AppRoute.schedule,
      AppRoute.settings,
      AppRoute.exam('attempt-sample'),
      AppRoute.auth,
    ]) {
      await go(tester, route);
      expect(gateScreen, findsOneWidget, reason: route);
    }
  });

  testWidgets('signed out, the gate still comes first', (tester) async {
    await TestHarness.pumpApp(
      tester,
      role: null,
      locale: AppLocale.en,
      appStatus: AppStatusScenario.maintenance,
    );
    expect(gateScreen, findsOneWidget);
    sl<FixtureScenario>().appStatus = AppStatusScenario.normal;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(gateScreen, findsNothing);
    expect(find.byType(PhoneField), findsOneWidget);
  });

  testWidgets('“Update now” opens the store page', (tester) async {
    final store = _Store();
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      appStatus: AppStatusScenario.forceUpdate,
      store: store,
    );
    await tester.tap(find.text('Update now'));
    await tester.pump();
    expect(store.opened, [Uri.parse(play)]);
    expect(gateScreen, findsOneWidget, reason: 'still old: still closed');
  });

  testWidgets('when maintenance ends, “Retry” opens the app where it '
      'was going', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      appStatus: AppStatusScenario.maintenance,
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(gateScreen, findsOneWidget, reason: 'still in maintenance');
    sl<FixtureScenario>().appStatus = AppStatusScenario.normal;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(gateScreen, findsNothing);
    expect(find.byType(UsaydMobileScaffold), findsWidgets);
  });

  testWidgets('a running app is closed as soon as the dashboard asks', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    expect(gateScreen, findsNothing);
    await recheck(tester, AppStatusScenario.forceUpdate);
    expect(gateScreen, findsOneWidget);
    await recheck(tester, AppStatusScenario.normal);
    expect(gateScreen, findsNothing);
  });

  group('optional update', () {
    final sheetTitle = find.text('A new version is available');

    testWidgets('is a sheet on top of the app; “Later” hides it for three '
        'days', (tester) async {
      await TestHarness.pumpApp(
        tester,
        locale: AppLocale.en,
        appStatus: AppStatusScenario.optionalUpdate,
      );
      expect(gateScreen, findsNothing);
      expect(sheetTitle, findsOneWidget);
      expect(find.textContaining('1.4.0'), findsOneWidget);
      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();
      expect(sheetTitle, findsNothing);
      final store = sl<AppStatusLocalStore>() as InMemoryAppStatusLocalStore;
      expect(store.values.keys, contains('snooze_1.4.0'));
      await go(tester, AppRoute.schedule);
      await recheck(tester, AppStatusScenario.optionalUpdate);
      expect(sheetTitle, findsNothing);
    });

    testWidgets('after “Update” it does not return in this session', (
      tester,
    ) async {
      final store = _Store();
      await TestHarness.pumpApp(
        tester,
        locale: AppLocale.en,
        appStatus: AppStatusScenario.optionalUpdate,
        store: store,
      );
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      expect(store.opened, [Uri.parse(play)]);
      expect(sheetTitle, findsNothing);
      await go(tester, AppRoute.schedule);
      await recheck(tester, AppStatusScenario.optionalUpdate);
      expect(sheetTitle, findsNothing);
    });

    testWidgets('waits until the exam is over', (tester) async {
      await TestHarness.pumpApp(tester, locale: AppLocale.en);
      await go(tester, AppRoute.exam('attempt-sample'));
      await recheck(tester, AppStatusScenario.optionalUpdate);
      expect(sheetTitle, findsNothing);
      await go(tester, AppRoute.home);
      expect(sheetTitle, findsOneWidget);
    });
  });
}

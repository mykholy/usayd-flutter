import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/base/main_app.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/connection/connection_cubit.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/catalog/dev_menu.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_auth_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';

import '../helpers/test_harness.dart';

/// USYD-754 on the whole app (sample data): the strip appears when the
/// connection goes, offline screens reload by themselves when it returns,
/// and the strip hands the status-bar inset over to the app.
void main() {
  final strip = find.byType(ConnectionStrip);
  Finder inStrip(String text) =>
      find.descendant(of: strip, matching: find.text(text));

  for (final (locale, title) in [
    (AppLocale.ar, 'لا يوجد اتصال بالإنترنت'),
    (AppLocale.en, 'No internet connection'),
  ]) {
    for (final mode in InterfaceMode.values) {
      testWidgets('${locale.name} · ${mode.name}: offline shows the strip '
          'above the screen’s offline state', (tester) async {
        await TestHarness.pumpApp(
          tester,
          locale: locale,
          mode: mode,
          state: FixtureState.offline,
        );
        expect(inStrip(title), findsOneWidget);
        expect(tester.getTopLeft(strip).dy, 0);
        expect(
          tester
              .renderObject<RenderParagraph>(inStrip(title))
              .text
              .style
              ?.decoration,
          anyOf(isNull, TextDecoration.none),
          reason: 'no “missing Material” underline above the navigator',
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('online: no strip', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    expect(strip, findsNothing);
  });

  testWidgets('when the connection returns the screen reloads by itself, '
      '“Back online” shows, then the strip hides', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      state: FixtureState.offline,
    );
    expect(find.text('You’re offline'), findsWidgets);

    sl<FixtureScenario>().value = FixtureState.data;
    await tester.tap(inStrip('Retry'));
    await tester.pumpAndSettle();
    expect(inStrip('Back online'), findsOneWidget);
    expect(find.text('You’re offline'), findsNothing);
    expect(find.textContaining('Assalamu alaykum'), findsWidgets);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(strip, findsNothing);
  });

  testWidgets('a screen that fails offline brings the strip, even when the '
      'system reported no change', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    expect(strip, findsNothing);
    sl<FixtureScenario>().value = FixtureState.offline;
    GoRouter.of(
      tester.element(find.byType(UsaydMobileScaffold).first),
    ).go(AppRoute.schedule);
    await tester.pumpAndSettle();
    expect(find.text('You’re offline'), findsWidgets);
    expect(inStrip('No internet connection'), findsOneWidget);
  });

  testWidgets('a network without the server reads “Can’t connect right now”', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    sl<FixtureScenario>().serverDown = true;
    sl<ConnectionCubit>().reportFailure();
    await tester.pumpAndSettle();
    expect(inStrip('Can’t connect right now'), findsOneWidget);
    expect(inStrip('Retry'), findsOneWidget);
  });

  testWidgets('the strip takes over the status-bar inset', (tester) async {
    tester.view
      ..padding = const FakeViewPadding(top: 72)
      ..viewPadding = const FakeViewPadding(top: 72);
    addTearDown(tester.view.reset);
    double appInset() =>
        MediaQuery.paddingOf(tester.element(find.byType(Navigator).first)).top;

    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    expect(appInset(), 24, reason: 'online: the app pads for the status bar');

    sl<FixtureScenario>().value = FixtureState.offline;
    await sl<ConnectionCubit>().check(manual: true);
    await tester.pumpAndSettle();
    final box = tester.getRect(strip);
    expect(box.top, 0);
    expect(box.height, greaterThanOrEqualTo(24 + 44));
    expect(appInset(), 0, reason: 'the strip already covers the status bar');
    expect(
      tester.getTopLeft(find.byType(Navigator).first).dy,
      box.bottom,
      reason: 'the app starts below the strip, nothing is covered',
    );
  });

  testWidgets('dev menu: “Server unreachable” shows the strip', (tester) async {
    TestHarness.reduceMotion(tester);
    TestHarness.setBreakpoint(tester, ScreenBreakpoint.standardPhone);
    await TestHarness.configureFixtures(
      auth: FixtureAuthDataSource(startSignedIn: true),
    );
    final reload = ValueNotifier(0);
    await tester.pumpWidget(
      UsaydApp(
        showSampleMarkers: true,
        reload: reload,
        overlayBuilder: (context, child) =>
            DevMenu(reload: reload, child: child),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(UsaydIcons.settings));
    await tester.pumpAndSettle();
    final chip = find.text('Server unreachable');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(inStrip('تعذّر الاتصال الآن'), findsOneWidget);
  });
}

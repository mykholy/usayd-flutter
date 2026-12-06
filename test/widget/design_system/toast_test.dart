import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';

import '../../helpers/test_harness.dart';

/// USYD-758: the toast's look, motion and gestures.
void main() {
  ToastController toasts() => sl<ToastController>();
  final card = find.byWidgetPredicate(
    (w) =>
        w is Semantics &&
        (w.properties.liveRegion ?? false) &&
        (w.properties.label?.isNotEmpty ?? false),
    description: 'toast card',
  );
  Finder inToast(Finder f) => find.descendant(of: card, matching: f);

  Future<void> pumpHost(
    WidgetTester tester, {
    AppLocale locale = AppLocale.en,
    InterfaceMode mode = InterfaceMode.pro,
    bool motion = false,
    ScreenBreakpoint? breakpoint,
  }) => TestHarness.pumpUsaydWidget(
    tester,
    const SizedBox(height: 400),
    locale: locale,
    mode: mode,
    motion: motion,
    breakpoint: breakpoint,
  );

  Future<void> show(WidgetTester tester, ToastMessage message) async {
    toasts().show(message);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  for (final locale in AppLocale.values) {
    for (final mode in InterfaceMode.values) {
      testWidgets('${locale.name} · ${mode.name}: tone, text and a single '
          'announcement', (tester) async {
        await pumpHost(tester, locale: locale, mode: mode);
        await show(
          tester,
          const ToastMessage(
            tone: ToastTone.success,
            title: 'Report published',
            message: 'Parents can see it now',
          ),
        );
        expect(inToast(find.text('Report published')), findsOneWidget);
        expect(inToast(find.text('Parents can see it now')), findsOneWidget);
        final semantics = tester.getSemantics(card);
        final tone = locale == AppLocale.en ? 'Success' : 'نجاح';
        expect(
          semantics.label,
          '$tone: Report published. Parents can see it now',
        );
        expect(semantics.hasFlag(SemanticsFlag.isLiveRegion), isTrue);
        final top = tester.getTopLeft(card).dy;
        expect(top, greaterThanOrEqualTo(8));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the icon sits at the reading start (RTL in Arabic)', (
    tester,
  ) async {
    await pumpHost(tester, locale: AppLocale.ar);
    await show(
      tester,
      const ToastMessage(tone: ToastTone.info, title: 'معلومة جديدة'),
    );
    final icon = tester.getCenter(inToast(find.byIcon(UsaydIcons.info)));
    final text = tester.getCenter(inToast(find.text('معلومة جديدة')));
    expect(icon.dx, greaterThan(text.dx));
  });

  testWidgets('leaves by itself after 4 s', (tester) async {
    await pumpHost(tester);
    await show(tester, const ToastMessage(tone: ToastTone.info, title: 'Hi'));
    await tester.pump(const Duration(seconds: 3));
    expect(card, findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump();
    expect(card, findsNothing);
  });

  testWidgets('close and the action are real buttons', (tester) async {
    await pumpHost(tester);
    var retried = 0;
    await show(
      tester,
      ToastMessage(
        tone: ToastTone.error,
        title: 'Not sent',
        actionLabel: 'Retry',
        onAction: () => retried++,
      ),
    );
    final target = UsaydMode.pro.minTarget;
    expect(
      tester.getSize(inToast(find.bySemanticsLabel('Retry'))).height,
      greaterThanOrEqualTo(target),
    );
    await tester.tap(inToast(find.text('Retry')));
    await tester.pumpAndSettle();
    expect(retried, 1);
    expect(card, findsNothing);

    await show(tester, const ToastMessage(tone: ToastTone.info, title: 'Hi'));
    await tester.tap(inToast(find.bySemanticsLabel('Close')));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
  });

  testWidgets('a swipe up or sideways dismisses; a small drag springs back', (
    tester,
  ) async {
    await pumpHost(tester, motion: true);
    // The first frame starts the ticker; the second runs it out.
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      await tester.pump();
    }

    await show(tester, const ToastMessage(tone: ToastTone.info, title: 'One'));
    final rest = tester.getTopLeft(card).dy;
    await tester.drag(card, const Offset(0, -12));
    await settle();
    expect(card, findsOneWidget, reason: 'too small to dismiss');
    expect(tester.getTopLeft(card).dy, moreOrLessEquals(rest, epsilon: 0.5));

    await tester.fling(card, const Offset(0, -120), 900);
    await settle();
    expect(card, findsNothing);

    await show(tester, const ToastMessage(tone: ToastTone.info, title: 'Two'));
    await tester.drag(card, const Offset(260, 0));
    await settle();
    expect(card, findsNothing);
  });

  testWidgets('holding it keeps it on screen', (tester) async {
    await pumpHost(tester);
    await show(tester, const ToastMessage(tone: ToastTone.info, title: 'Hold'));
    final finger = await tester.startGesture(tester.getCenter(card));
    await tester.pump(const Duration(seconds: 10));
    expect(card, findsOneWidget);
    await finger.up();
    await tester.pump(const Duration(seconds: 2));
    expect(card, findsOneWidget, reason: 'the rest of the 4 s is left');
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await tester.pump();
    expect(card, findsNothing);
  });

  testWidgets('it drops in on a spring and shows the countdown', (
    tester,
  ) async {
    await pumpHost(tester, motion: true);
    toasts().info('Moving');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final start = tester.getTopLeft(card).dy;
    await tester.pump(const Duration(milliseconds: 600));
    final landed = tester.getTopLeft(card).dy;
    expect(start, lessThan(landed), reason: 'comes down from above');
    expect(
      find.descendant(of: card, matching: find.byType(FractionallySizedBox)),
      findsOneWidget,
    );
  });

  testWidgets('reduced motion: no movement and no countdown line', (
    tester,
  ) async {
    await pumpHost(tester);
    toasts().info('Still');
    await tester.pump();
    await tester.pump();
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: card, matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, 1);
    expect(
      find.descendant(of: card, matching: find.byType(FractionallySizedBox)),
      findsNothing,
    );
  });

  testWidgets('Kids: a round tile and a bigger pill', (tester) async {
    await pumpHost(tester, mode: InterfaceMode.kids);
    await show(
      tester,
      const ToastMessage(tone: ToastTone.success, title: 'ممتاز'),
    );
    final tile = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: inToast(find.byIcon(UsaydIcons.circleCheck)),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((tile.decoration as BoxDecoration).shape, BoxShape.circle);
  });

  for (final locale in AppLocale.values) {
    testWidgets('${locale.name}: fits 360 px at text ×2.0', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpHost(
        tester,
        locale: locale,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      await show(
        tester,
        ToastMessage(
          tone: ToastTone.warning,
          title: 'Can’t connect right now to the server',
          message: 'We will try again in a moment, nothing is lost.',
          actionLabel: 'Retry',
          onAction: () {},
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('in the app it sits under the connection strip', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      state: FixtureState.offline,
    );
    final strip = find.byType(ConnectionStrip);
    expect(strip, findsOneWidget);
    await show(tester, const ToastMessage(tone: ToastTone.info, title: 'Hi'));
    expect(
      tester.getTopLeft(card).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(strip).dy),
    );
    expect(
      tester
          .renderObject<RenderParagraph>(inToast(find.text('Hi')))
          .text
          .style
          ?.decoration,
      anyOf(isNull, TextDecoration.none),
      reason: 'no “missing Material” underline above the navigator',
    );
  });
}

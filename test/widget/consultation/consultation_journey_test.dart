import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';

import '../../helpers/test_harness.dart';

Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

final _page = find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

Future<void> _go(WidgetTester tester, String location) async {
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(location);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: _page);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Finder _keyed(String prefix) => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith(prefix),
);

void main() {
  testWidgets('learner books a consultation: teacher → time → pay → booked', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, AppRoute.consultation);
    await tester.tap(find.text('Choose').first);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-019-BOOK'), findsOneWidget);

    // Continue is off until an hour is chosen.
    final cont = find.widgetWithText(UsaydButton, 'Continue to payment');
    expect(tester.widget<UsaydButton>(cont).onPressed, isNull);

    await tester.tap(find.text('30 min'));
    await tester.pumpAndSettle();
    await tester.tap(_keyed('consult-day-').first);
    await tester.pumpAndSettle();
    // The first enabled hour (taken ones are disabled, not hidden).
    final hour = _keyed('consult-hour-')
        .evaluate()
        .map((e) => find.byWidget(e.widget))
        .firstWhere(
          (h) =>
              tester
                  .widget<InkWell>(
                    find.descendant(of: h, matching: find.byType(InkWell)),
                  )
                  .onTap !=
              null,
        );
    await _tapVisible(tester, hour);
    expect(tester.widget<UsaydButton>(cont).onPressed, isNotNull);

    await tester.enterText(
      find.byType(EditableText),
      'Is wiping over socks valid?',
    );
    await _tapVisible(tester, cont);
    expect(_screen('UX-MOBILE-019-PAY'), findsOneWidget);
    expect(find.text('Is wiping over socks valid?'), findsOneWidget);
    expect(find.textContaining('Held for you until'), findsOneWidget);

    await tester.tap(find.widgetWithText(UsaydButton, 'Pay 89 SAR'));
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-019-DONE'), findsOneWidget);
    expect(
      find.text('The teacher has been notified of your booking.'),
      findsOneWidget,
    );

    // The booking is listed with its status.
    await tester.tap(find.widgetWithText(UsaydButton, 'My consultations'));
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-019-MINE'), findsOneWidget);
    expect(find.text('Waiting for the teacher'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('My consultations is empty before any booking', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, AppRoute.consultationMine);
    expect(_screen('UX-MOBILE-019-MINE'), findsOneWidget);
    expect(find.text('Waiting for the teacher'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pay without a hold shows the not-found panel', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, AppRoute.consultationPay);
    expect(_screen('UX-MOBILE-019-PAY'), findsOneWidget);
    expect(find.textContaining('HOLD_NOT_FOUND'), findsOneWidget);
  });
}

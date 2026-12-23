import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/features/auth/presentation/child_account.dart';
import 'package:usayd_flutter/features/auth/presentation/cubits/session_cubit.dart';
import 'package:usayd_flutter/features/subscription/presentation/activation_screen.dart';
import 'package:usayd_flutter/features/subscription/presentation/billing_screen.dart';
import 'package:usayd_flutter/features/subscription/presentation/checkout_review_screen.dart';
import 'package:usayd_flutter/features/subscription/presentation/child_money_gate.dart';
import 'package:usayd_flutter/features/subscription/presentation/schedule_builder_screen.dart';
import 'package:usayd_flutter/features/today/domain/entities/today_entities.dart';
import 'package:usayd_flutter/features/today/presentation/widgets/home_showcase.dart';

import '../../helpers/test_harness.dart';

/// USYD-783: a child (Kids profile, or a minor in limited mode) never meets a
/// price, Pay, Subscribe, billing or a refund, on any step of the journey.
/// Two locks guard each money screen: the route guard (sends the child home)
/// and [ChildMoneyGate] (never builds the screen). Each is tested alone.

enum _Child { kids, minor }

const _keyPrefixes = [
  'billing-',
  'review-',
  'refund-',
  'renew',
  'activation-',
  'schedule-',
  'plan-price',
];

const _moneyRoutes = [
  AppRoute.billing,
  AppRoute.subscribeSchedule,
  AppRoute.subscribeReview,
  AppRoute.subscribeWelcome,
];

Future<void> _open(WidgetTester tester, _Child who) => TestHarness.pumpApp(
  tester,
  locale: AppLocale.en,
  mode: who == _Child.kids ? InterfaceMode.kids : InterfaceMode.pro,
  minor: who == _Child.minor,
);

BuildContext _ctx(WidgetTester tester) =>
    tester.element(find.byType(UsaydMobileScaffold).first);

String _path(WidgetTester tester) =>
    GoRouter.of(_ctx(tester)).routerDelegate.currentConfiguration.uri.path;

/// Nothing on screen is money: no widget keyed like a money control, no
/// currency, no Pay or Subscribe.
void _expectNoMoney() {
  final keys = [
    for (final e
        in find.byWidgetPredicate((w) => w.key is ValueKey<String>).evaluate())
      (e.widget.key! as ValueKey<String>).value,
  ];
  expect(
    keys.where((k) => _keyPrefixes.any(k.startsWith)),
    isEmpty,
    reason: 'a money control is on screen for a child',
  );
  for (final text in ['SAR', 'EGP', 'Pay', 'Subscribe', 'Refund', 'Renew']) {
    expect(find.textContaining(text), findsNothing, reason: text);
  }
  expect(find.textContaining(RegExp(r'\d+\s?(SAR|EGP)')), findsNothing);
}

Future<void> _push(WidgetTester tester, Widget child) async {
  unawaited(
    Navigator.of(
      _ctx(tester),
      rootNavigator: true,
    ).push(MaterialPageRoute<void>(builder: (_) => child)),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('isChildAccount', () {
    SessionValue session({bool minor = false}) => SessionValue(
      status: SessionStatus.signedIn,
      user: UserProfile(
        id: 1,
        name: 'Sample learner',
        email: 'learner@example.com',
        locale: 'en',
        country: 'SA',
        timezone: 'Asia/Riyadh',
        status: 'active',
        role: 'learner',
        isMinor: minor,
      ),
    );

    test('Kids mode is a child', () {
      expect(isChildAccount(session(), InterfaceMode.kids), isTrue);
    });
    test('a minor in limited mode is a child, even in Pro mode', () {
      expect(isChildAccount(session(minor: true), InterfaceMode.pro), isTrue);
    });
    test('both is a child', () {
      expect(isChildAccount(session(minor: true), InterfaceMode.kids), isTrue);
    });
    test('an adult in Pro mode is not a child', () {
      expect(isChildAccount(session(), InterfaceMode.pro), isFalse);
    });
  });

  for (final who in _Child.values) {
    group(who.name, () {
      for (final route in _moneyRoutes) {
        testWidgets('route guard: $route leads home, no money', (t) async {
          await _open(t, who);
          GoRouter.of(_ctx(t)).go(route);
          await t.pumpAndSettle();
          expect(_path(t), isNot(route));
          expect(
            _path(t),
            who == _Child.kids ? AppRoute.kidsToday : AppRoute.home,
          );
          _expectNoMoney();
        });
      }

      final screens = <String, Widget>{
        'billing': const BillingScreen(),
        'schedule': const ScheduleBuilderScreen(),
        'review': const CheckoutReviewScreen(),
        'welcome': const ActivationScreen(),
      };
      for (final entry in screens.entries) {
        testWidgets('gate alone: ${entry.key} is never built', (t) async {
          await _open(t, who);
          await _push(t, ChildMoneyGate(child: entry.value));
          expect(find.byType(BillingScreen), findsNothing);
          expect(find.byType(ScheduleBuilderScreen), findsNothing);
          expect(find.byType(CheckoutReviewScreen), findsNothing);
          expect(find.byType(ActivationScreen), findsNothing);
          expect(find.text('Ask your guardian'), findsWidgets);
          _expectNoMoney();
        });
      }

      testWidgets('plans list shows no price and no change-plan', (t) async {
        await _open(t, who);
        GoRouter.of(_ctx(t)).go(AppRoute.plans);
        await t.pumpAndSettle();
        expect(find.byType(UsaydMobileScaffold), findsWidgets);
        expect(find.text('Change your plan'), findsNothing);
        expect(find.byType(PlanPriceText), findsNothing);
        _expectNoMoney();
      });

      testWidgets('the price widget itself draws nothing', (t) async {
        await _open(t, who);
        await _push(
          t,
          const Scaffold(
            body: PlanPriceText(
              price: PlanPrice(amountMinor: 19900, currency: 'SAR'),
            ),
          ),
        );
        expect(find.byType(PlanPriceText), findsOneWidget);
        expect(find.textContaining('SAR'), findsNothing);
        expect(find.textContaining('199'), findsNothing);
      });

      testWidgets('a plan link opens Ask your guardian, no price', (t) async {
        await _open(t, who);
        GoRouter.of(_ctx(t)).go('/plans/plan-steady');
        await t.pumpAndSettle();
        expect(find.text('Ask your guardian'), findsOneWidget);
        _expectNoMoney();
      });
    });
  }

  testWidgets('an adult still reaches billing', (t) async {
    await TestHarness.pumpApp(t, locale: AppLocale.en);
    GoRouter.of(_ctx(t)).go(AppRoute.billing);
    await t.pumpAndSettle();
    expect(_path(t), AppRoute.billing);
  });

  testWidgets('control: an adult does see the plan prices (scanner works)', (
    t,
  ) async {
    await TestHarness.pumpApp(t, locale: AppLocale.en);
    GoRouter.of(_ctx(t)).go(AppRoute.plans);
    await t.pumpAndSettle();
    expect(find.textContaining('SAR'), findsWidgets);
    expect(find.byType(PlanPriceText), findsWidgets);
    expect(find.text('Change your plan'), findsOneWidget);
  });
}

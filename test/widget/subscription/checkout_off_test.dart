import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_activation_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/activation_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/today/presentation/widgets/home_showcase.dart';

import '../../helpers/test_harness.dart';

/// USYD-784: with `checkout_v1` off there is no price, Pay, Subscribe or
/// refund anywhere, even when the server has all of them: the sample data
/// stays in place and only the flag is off.
const _flagSets = {
  'production defaults': FeatureFlags(),
  'everything else on': FeatureFlags(
    kidsMode: true,
    guardianConsentV1: true,
    chatV1: true,
    lessonChangesV1: true,
  ),
};

final _routes = [
  AppRoute.home,
  AppRoute.plans,
  AppRoute.plan('plan-steady'),
  AppRoute.teachers,
  '/profiles/teacher/teacher-1',
  AppRoute.settings,
  AppRoute.billing,
  AppRoute.subscribeSchedule,
  AppRoute.subscribeReview,
  AppRoute.subscribeWelcome,
];

final _money = RegExp(
  r'SAR|EGP|\bPay\b|Subscribe|Refund|Renew now',
  caseSensitive: false,
);

/// Every piece of text in the tree, on or off screen.
List<String> _texts(WidgetTester t) => [
  for (final w in t.widgetList<RichText>(
    find.byType(RichText, skipOffstage: false),
  ))
    w.text.toPlainText(),
  // What a screen reader says: plan cards put the price in their label.
  for (final s in t.widgetList<Semantics>(
    find.byType(Semantics, skipOffstage: false),
  ))
    ?s.properties.label,
];

void _expectNoMoney(WidgetTester t, String where) {
  expect(_texts(t).where(_money.hasMatch), isEmpty, reason: where);
}

Future<void> _open(WidgetTester t, FeatureFlags flags) => TestHarness.pumpApp(
  t,
  locale: AppLocale.en,
  flags: flags,
  breakpoint: ScreenBreakpoint.tablet,
  beforeLaunch: () {
    // A state where billing would have the most to show.
    (sl<BillingRemoteDataSource>() as FixtureBillingDataSource).status =
        BillingStatus.renewalDueSoon;
  },
);

Future<void> _go(WidgetTester t, String route) async {
  GoRouter.of(t.element(find.byType(UsaydMobileScaffold).first)).go(route);
  await t.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: name, value: flags) in _flagSets.entries) {
    group(name, () {
      for (final route in _routes) {
        testWidgets('$route: no price, Pay, Subscribe or refund', (t) async {
          await _open(t, flags);
          await _go(t, route);
          _expectNoMoney(t, route);
        });
      }

      testWidgets('the plan sheet offers Available soon / Notify me', (
        t,
      ) async {
        await _open(t, flags);
        await _go(t, AppRoute.plan('plan-steady'));
        expect(find.text('Available soon'), findsOneWidget);
        expect(find.text('Notify me'), findsOneWidget);
        _expectNoMoney(t, 'plan sheet');
      });

      testWidgets('plan cards show the price slot, not a price', (t) async {
        await _open(t, flags);
        await _go(t, AppRoute.plans);
        expect(find.byType(PlanPriceText), findsWidgets);
        // Dev builds draw the owner's slot; release builds its safe words.
        expect(
          find.byWidgetPredicate(
            (w) => w is ContentSlot && w.slotKey == 'pricing.plan_price',
          ),
          findsWidgets,
        );
      });
    });
  }

  testWidgets('a welcome that failed to load never says subscribed', (t) async {
    await TestHarness.pumpApp(
      t,
      locale: AppLocale.en,
      beforeLaunch: () async {
        await sl.unregister<ActivationRemoteDataSource>();
        sl.registerSingleton<ActivationRemoteDataSource>(
          const PendingActivationRemoteDataSource(),
        );
      },
    );
    await _go(t, AppRoute.subscribeWelcome);
    expect(find.textContaining('NOT_INTEGRATED'), findsOneWidget);
    expect(find.text('You\'re subscribed'), findsNothing);
  });

  testWidgets('a welcome still processing never says subscribed', (t) async {
    await TestHarness.pumpApp(
      t,
      locale: AppLocale.en,
      beforeLaunch: () {
        (sl<ActivationRemoteDataSource>() as FixtureActivationDataSource)
                .processingReads =
            1;
      },
    );
    await _go(t, AppRoute.subscribeWelcome);
    expect(find.text('Setting up your lessons…'), findsOneWidget);
    expect(find.text('You\'re subscribed'), findsNothing);
    await t.tap(find.byKey(const ValueKey('activation-retry')));
    await t.pumpAndSettle();
    expect(find.text('You\'re subscribed'), findsWidgets);
  });

  testWidgets('control: with checkout on the same scan finds money', (t) async {
    await _open(t, const FeatureFlags.designPreview());
    await _go(t, AppRoute.plans);
    expect(_texts(t).where(_money.hasMatch), isNotEmpty);
  });
}

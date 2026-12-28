import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/dev_clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_activation_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_lesson_change_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_subscription_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/sample_accounts.dart';
import 'package:usayd_flutter/features/schedule/data/datasources/lesson_change_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/activation_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/activation_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';

import '../../helpers/test_harness.dart';

/// USYD-784 · the subscription journey on sample data, tapped through the
/// screens. It stops where the app stops: paying is USYD-777. What follows a
/// payment starts from [_serverConfirmed], which no screen can reach.

late DevClock _clock;

Future<void> _launch(WidgetTester t, SampleAccount account) async {
  _clock = DevClock(testClock);
  await TestHarness.pumpApp(
    t,
    locale: AppLocale.en,
    clock: _clock,
    beforeLaunch: () => useSampleAccount(account),
  );
}

/// TEST ONLY: the sample server as it would be after a confirmed payment.
/// Stands in for the pay step; the app never claims a payment itself.
void _serverConfirmed() {
  (sl<BillingRemoteDataSource>() as FixtureBillingDataSource).status =
      BillingStatus.active;
  (sl<SubscriptionRemoteDataSource>() as FixtureSubscriptionDataSource)
          .hasPlan =
      true;
}

Future<void> _go(WidgetTester t, String route) async {
  GoRouter.of(t.element(find.byType(UsaydMobileScaffold).first)).go(route);
  await t.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

Finder _screen(String id) => _key('screen-$id');

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// Plan → teacher → weekly pattern → the review step with a hold and a quote.
Future<void> _chooseUpToQuote(WidgetTester t) async {
  await _go(t, AppRoute.plans);
  await _tap(t, find.text('Essential').first);
  await _tap(t, find.widgetWithText(UsaydButton, 'Subscribe'));
  await _tap(t, find.widgetWithText(UsaydButton, 'View profile').first);
  await _tap(t, find.text('Continue with this teacher'));
  expect(_screen('UX-MOBILE-018-SCHEDULE'), findsOneWidget);
  await _tap(t, _key('schedule-day-${DateTime.monday}'));
  while (find.text('Teacher busy').evaluate().isNotEmpty) {
    await _tap(
      t,
      find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('schedule-alt-'),
          )
          .first,
    );
  }
  await _tap(t, find.widgetWithText(UsaydButton, 'Continue'));
  expect(_screen('UX-MOBILE-018-REVIEW'), findsOneWidget);
}

void main() {
  testWidgets('a new learner: plan, teacher, times, hold, quote, agreements', (
    t,
  ) async {
    await _launch(t, SampleAccount.newLearner);
    await _chooseUpToQuote(t);
    expect(_key('review-countdown'), findsOneWidget);
    expect(_key('review-total'), findsOneWidget);
    expect(find.text('Essential · Monthly'), findsOneWidget);
    final pay = find.widgetWithText(UsaydButton, 'Pay 199 SAR');
    expect(t.widget<UsaydButton>(pay).onPressed, isNull);
    await _tap(t, _key('review-agree-terms'));
    await _tap(t, _key('review-agree-renewal'));
    expect(t.widget<UsaydButton>(pay).onPressed, isNotNull);
    // Pressing Pay must not look like a payment: there is no pay step yet.
    await _tap(t, pay);
    expect(_screen('UX-MOBILE-018-WELCOME'), findsNothing);
    expect(find.text('You\'re subscribed'), findsNothing);
  });

  testWidgets('after a confirmed payment: welcome, cancel in time, credit '
      'back, refund request', (t) async {
    await _launch(t, SampleAccount.newLearner);
    _serverConfirmed();
    await _go(t, AppRoute.subscribeWelcome);
    expect(find.text('You\'re subscribed'), findsWidgets);
    expect(_key('activation-lessons'), findsOneWidget);
    await _tap(t, _key('activation-done'));
    // Today opens with the next (sample) lesson on it.
    expect(find.byType(SlideToConfirm), findsOneWidget);

    await _go(t, AppRoute.schedule);
    await _tap(t, find.text('Manage lesson').last);
    await _tap(t, _key('manage-cancel'));
    expect(find.text('Your credit comes back'), findsOneWidget);
    await _tap(t, find.text('Cancel the lesson'));
    expect(
      find.text('Lesson cancelled. Your credit was returned.'),
      findsOneWidget,
    );
    final lessons =
        sl<LessonChangeRemoteDataSource>() as FixtureLessonChangeDataSource;
    expect(lessons.changes.cancelled, hasLength(1));
    await t.pumpAndSettle(const Duration(seconds: 8));

    await _go(t, AppRoute.billing);
    expect(_key('billing-status-active'), findsOneWidget);
    await _tap(t, _key('billing-payment-p1'));
    await _tap(t, _key('billing-refund'));
    await _tap(t, _key('refund-reason-plan'));
    await _tap(t, _key('refund-preview'));
    await _tap(t, _key('refund-confirm'));
    expect(find.text('Your refund request was sent.'), findsOneWidget);
  });

  testWidgets('the hold runs out: said so, and nothing can be paid', (t) async {
    await _launch(t, SampleAccount.newLearner);
    await _chooseUpToQuote(t);
    _clock.advance(const Duration(minutes: 11));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(_key('review-expired'), findsOneWidget);
    expect(find.textContaining('Pay '), findsNothing);
  });

  testWidgets('a slow confirmation that books only part of the month', (
    t,
  ) async {
    await _launch(t, SampleAccount.newLearner);
    _serverConfirmed();
    (sl<ActivationRemoteDataSource>() as FixtureActivationDataSource)
      ..outcome = ActivationOutcome.partial
      ..processingReads = 1;
    await _go(t, AppRoute.subscribeWelcome);
    expect(_key('activation-processing'), findsOneWidget);
    await _tap(t, _key('activation-retry'));
    expect(_key('activation-partial'), findsOneWidget);
    await _tap(t, _key('activation-book'));
    expect(_screen('UX-MOBILE-018-SCHEDULE'), findsOneWidget);
  });

  testWidgets('credits first: the lessons are booked afterwards', (t) async {
    await _launch(t, SampleAccount.newLearner);
    _serverConfirmed();
    (sl<ActivationRemoteDataSource>() as FixtureActivationDataSource).outcome =
        ActivationOutcome.creditsFirst;
    await _go(t, AppRoute.subscribeWelcome);
    expect(_key('activation-credits-first'), findsOneWidget);
    expect(_key('activation-lessons'), findsNothing);
    await _tap(t, _key('activation-book'));
    expect(_screen('UX-MOBILE-018-SCHEDULE'), findsOneWidget);
  });

  group('sample accounts', () {
    const status = {
      SampleAccount.newLearner: 'none',
      SampleAccount.active: 'active',
      SampleAccount.pastDue: 'pastDue',
      SampleAccount.expired: 'expired',
      SampleAccount.guardianTwoChildren: 'none',
    };
    for (final MapEntry(key: account, value: name) in status.entries) {
      testWidgets('${account.name} has a $name subscription', (t) async {
        await _launch(t, account);
        await _go(t, AppRoute.billing);
        expect(_key('billing-status-$name'), findsOneWidget);
      });
    }

    testWidgets('kidsChild never gets to billing', (t) async {
      await _launch(t, SampleAccount.kidsChild);
      await _go(t, AppRoute.billing);
      expect(_screen('UX-LEARNER-029'), findsNothing);
    });

    testWidgets('one account after another leaves nothing behind', (t) async {
      await _launch(t, SampleAccount.expired);
      useSampleAccount(SampleAccount.active);
      await _go(t, AppRoute.billing);
      expect(_key('billing-status-active'), findsOneWidget);
    });
  });
}

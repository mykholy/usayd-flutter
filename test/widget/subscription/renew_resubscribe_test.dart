import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_renewal_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/renewal_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/schedule_builder_screen.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

import '../../helpers/test_harness.dart';

Future<FixtureRenewalDataSource> _open(
  WidgetTester tester, {
  required BillingStatus status,
  AppLocale locale = AppLocale.en,
  void Function(FixtureRenewalDataSource data)? configure,
}) async {
  await TestHarness.pumpApp(tester, locale: locale);
  (sl<BillingRemoteDataSource>() as FixtureBillingDataSource).status = status;
  final data = sl<RenewalRemoteDataSource>() as FixtureRenewalDataSource;
  configure?.call(data);
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.billing);
  await tester.pumpAndSettle();
  return data;
}

Future<void> _action(WidgetTester t) async {
  final f = find.byKey(const ValueKey('billing-status-action'));
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

String _where(WidgetTester t) => GoRouter.of(
  t.element(find.byType(UsaydMobileScaffold).first),
).routeInformationProvider.value.uri.path;

final _total = find.byKey(const ValueKey('renew-now-total'));
final _pay = find.byKey(const ValueKey('renew-now-pay'));

void main() {
  group('Pay now (past due)', () {
    testWidgets('shows the grace end and the credit expiry', (t) async {
      await _open(t, status: BillingStatus.pastDue);
      expect(find.textContaining('Grace period ends on'), findsOneWidget);
      expect(find.textContaining('Unused credits expire on'), findsOneWidget);
    });

    testWidgets('shows the quote the server gives, not one of ours', (t) async {
      await _open(t, status: BillingStatus.pastDue);
      await _action(t);
      expect(find.text('Renew your plan'), findsOneWidget);
      expect(_total, findsOneWidget);
      expect(t.widget<Text>(_total).data, contains('349'));
      expect(find.textContaining('This quote is valid until'), findsOneWidget);
    });

    testWidgets('paying waits for the pay step and says so', (t) async {
      await _open(t, status: BillingStatus.pastDue);
      await _action(t);
      expect(t.widget<UsaydButton>(_pay).onPressed, isNull);
    });

    testWidgets('a quote that fails can be fetched again', (t) async {
      await _open(t, status: BillingStatus.pastDue);
      sl<FixtureScenario>().value = FixtureState.offline;
      await _action(t);
      expect(_total, findsNothing);
      sl<FixtureScenario>().value = FixtureState.data;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(_total, findsOneWidget);
    });

    testWidgets('Close leaves the screen as it was', (t) async {
      await _open(t, status: BillingStatus.pastDue);
      await _action(t);
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();
      expect(find.text('Renew your plan'), findsNothing);
      expect(_where(t), AppRoute.billing);
    });

    testWidgets('large text does not overflow', (t) async {
      await _open(t, status: BillingStatus.pastDue);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await _action(t);
      expect(t.takeException(), isNull);
      expect(_total, findsOneWidget);
    });
  });

  group('Renewal due soon', () {
    testWidgets('the learner completes it: Review opens the quote', (t) async {
      await _open(
        t,
        status: BillingStatus.renewalDueSoon,
        configure: (d) {
          d.priceChangeAnswered = true;
          d.charge = RenewalCharge.learner;
        },
      );
      await _action(t);
      expect(find.text('Renew your plan'), findsOneWidget);
      expect(_total, findsOneWidget);
    });

    testWidgets('the server charges it: nothing to pay here', (t) async {
      await _open(
        t,
        status: BillingStatus.renewalDueSoon,
        configure: (d) => d.priceChangeAnswered = true,
      );
      await _action(t);
      expect(find.text('Renew your plan'), findsNothing);
    });
  });

  group('Resubscribe', () {
    for (final status in [BillingStatus.expired, BillingStatus.cancelled]) {
      testWidgets('${status.name}: keeps the plan, the teacher and the times '
          'when the server says they are free', (t) async {
        await _open(t, status: status);
        await _action(t);
        final draft = sl<SubscribeDraft>();
        expect(find.byType(ScheduleBuilderScreen), findsOneWidget);
        expect(draft.selection?.planId, 'plan-steady');
        expect(draft.teacherId, 'teacher-1');
        expect(draft.pattern, isNotNull);
        expect(draft.pattern!.slots, hasLength(2));
      });
    }

    testWidgets('keeps the teacher but not the times when they are taken', (
      t,
    ) async {
      await _open(
        t,
        status: BillingStatus.expired,
        configure: (d) => d.patternFree = false,
      );
      await _action(t);
      final draft = sl<SubscribeDraft>();
      expect(find.byType(ScheduleBuilderScreen), findsOneWidget);
      expect(draft.teacherId, 'teacher-1');
      // The builder starts from an empty week, not from the old one.
      expect(draft.pattern!.slots, isEmpty);
      expect(t.takeException(), isNull);
    });

    testWidgets('no button when the server does not allow it', (t) async {
      await _open(t, status: BillingStatus.expired);
      (sl<BillingRemoteDataSource>() as FixtureBillingDataSource)
              .canResubscribe =
          false;
      GoRouter.of(
        t.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.home);
      await t.pumpAndSettle();
      GoRouter.of(
        t.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.billing);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('billing-status-action')), findsNothing);
    });

    testWidgets('Arabic reads right to left', (t) async {
      await _open(t, status: BillingStatus.pastDue, locale: AppLocale.ar);
      await _action(t);
      expect(find.text('تجديد باقتك'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}

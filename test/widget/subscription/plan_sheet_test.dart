import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/contracts/api_contract.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/checkout_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/plan_sheet.dart';

import '../../helpers/test_harness.dart';

const _price = PlanTermPrice(
  term: PlanTerm.monthly,
  amountMinor: 19900,
  currency: 'SAR',
  perLessonMinor: 4975,
);
const _yearly = PlanTermPrice(
  term: PlanTerm.annual,
  amountMinor: 214800,
  currency: 'SAR',
  perLessonMinor: 4475,
  savingMinor: 24000,
);

SubscriptionPlan _plan(String id, {bool current = false}) => SubscriptionPlan(
  id: id,
  name: LocalizedText(ar: id, en: 'Plan $id'),
  lessonsPerMonth: 4,
  minutesPerLesson: 30,
  terms: const [_price, _yearly],
  isCurrent: current,
);

class _Source implements SubscriptionRemoteDataSource {
  _Source(this.catalog);

  final PlanCatalog catalog;
  final waitlisted = <String?>[];

  @override
  Future<PlanCatalog> getCatalog() async => catalog;

  @override
  Future<SeriesHold> holdSeries({
    required String planId,
    required PlanTerm term,
    required String teacherId,
    required List<DateTime> startsUtc,
    required String idempotencyKey,
    String? learnerId,
  }) => throw UnimplementedError();

  @override
  Future<void> releaseHold(String holdId) => throw UnimplementedError();

  @override
  Future<CheckoutQuote> requestQuote({
    required String holdId,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<TeacherAvailability> getAvailability({
    required String teacherId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => Future.error(UnimplementedError());

  @override
  Future<void> joinWaitlist({String? planId}) async => waitlisted.add(planId);
}

/// Replaces the sample backend, and optionally the flags, before the sheet.
_Source _use(PlanCatalog catalog, {FeatureFlags? flags}) {
  final source = _Source(catalog);
  sl.unregister<SubscriptionRemoteDataSource>();
  sl.registerSingleton<SubscriptionRemoteDataSource>(source);
  if (flags != null) {
    sl.unregister<FeatureFlags>();
    sl.registerSingleton<FeatureFlags>(flags);
  }
  return source;
}

Future<void> _open(WidgetTester tester, String planId) async {
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.plan(planId));
  await tester.pumpAndSettle();
}

/// Only inside the sheet: the plans list behind it has its own prices.
Finder _inSheet(Finder f) =>
    find.descendant(of: find.byType(PlanSheet), matching: f);

final _priceText = find.byKey(const ValueKey('plan-price'));
final _subscribe = find.widgetWithText(UsaydButton, 'Subscribe');
final _pay = find.textContaining('Pay');

void main() {
  testWidgets('ready: price, term switch and Subscribe', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    _use(PlanCatalog(plans: [_plan('a')]));
    await _open(tester, 'a');

    expect(find.text('Plan a'), findsOneWidget);
    expect(_priceText, findsOneWidget);
    expect(tester.widget<Text>(_priceText).data, contains('199'));
    expect(_subscribe, findsOneWidget);

    await tester.tap(find.text('Yearly'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(_priceText).data, contains('2,148'));
    expect(find.textContaining('Save'), findsOneWidget);
  });

  testWidgets('a learner with a plan: marked, others say Contact support', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    _use(PlanCatalog(plans: [_plan('a', current: true), _plan('b')]));
    await _open(tester, 'a');
    expect(find.text('Your plan'), findsWidgets);
    expect(_subscribe, findsNothing);

    Navigator.of(tester.element(find.text('Plan a'))).pop();
    await tester.pumpAndSettle();
    await _open(tester, 'b');
    expect(_subscribe, findsNothing);
    expect(find.text('Contact support'), findsOneWidget);
  });

  testWidgets('checkout off: no price, no Subscribe, Notify me works', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    final source = _use(
      PlanCatalog(plans: [_plan('a')]),
      flags: const FeatureFlags(),
    );
    await _open(tester, 'a');

    expect(find.text('Available soon'), findsOneWidget);
    expect(_priceText, findsNothing);
    expect(_subscribe, findsNothing);
    expect(_pay, findsNothing);
    expect(_inSheet(find.textContaining('SAR')), findsNothing);

    await tester.tap(find.text('Notify me'));
    await tester.pumpAndSettle();
    expect(source.waitlisted, ['a']);
    expect(find.text('You are on the list'), findsOneWidget);
  });

  testWidgets('country not served: waitlist, no price', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      state: FixtureState.empty,
    );
    await _open(tester, 'plan-essential');
    expect(find.text('Not available in your country yet'), findsOneWidget);
    expect(find.text('Join the waitlist'), findsOneWidget);
    expect(_priceText, findsNothing);
    expect(_subscribe, findsNothing);
  });

  testWidgets('kids profile: ask your guardian, never a price', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      mode: InterfaceMode.kids,
    );
    _use(PlanCatalog(plans: [_plan('a')]));
    await _open(tester, 'a');
    expect(find.text('Ask your guardian'), findsOneWidget);
    expect(_priceText, findsNothing);
    expect(_subscribe, findsNothing);
    expect(_inSheet(find.textContaining('SAR')), findsNothing);
  });

  testWidgets('a link to an unknown plan shows no sheet body', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    _use(PlanCatalog(plans: [_plan('a')]));
    await _open(tester, 'missing');
    expect(_priceText, findsNothing);
    expect(_subscribe, findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_refund_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/refund_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/refund_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/refund_sheet.dart';

import '../../helpers/test_harness.dart';

Future<FixtureRefundDataSource> _open(
  WidgetTester t, {
  AppLocale locale = AppLocale.en,
  void Function(FixtureRefundDataSource data)? configure,
}) async {
  await TestHarness.pumpApp(t, locale: locale);
  final data = sl<RefundRemoteDataSource>() as FixtureRefundDataSource;
  configure?.call(data);
  GoRouter.of(
    t.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.billing);
  await t.pumpAndSettle();
  return data;
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> _payment(WidgetTester t, String id) =>
    _tap(t, find.byKey(ValueKey('billing-payment-$id')));

Future<void> _toReview(WidgetTester t, {String reason = 'plan'}) async {
  await _payment(t, 'p1');
  await _tap(t, find.byKey(const ValueKey('billing-refund')));
  await _tap(t, find.byKey(ValueKey('refund-reason-$reason')));
  await _tap(t, find.byKey(const ValueKey('refund-preview')));
}

final _confirm = find.byKey(const ValueKey('refund-confirm'));
final _amount = find.byKey(const ValueKey('refund-amount'));
final _status = find.byKey(const ValueKey('refund-status'));

void main() {
  group('who sees the button', () {
    testWidgets('only an eligible payment', (t) async {
      await _open(t);
      await _payment(t, 'p1');
      expect(find.byKey(const ValueKey('billing-refund')), findsOneWidget);
    });

    testWidgets('a refused payment says why and offers support', (t) async {
      await _open(t);
      await _payment(t, 'p2');
      expect(find.byKey(const ValueKey('billing-refund')), findsNothing);
      await _tap(t, find.byKey(const ValueKey('billing-refund-why')));
      expect(find.text("This payment can't be refunded"), findsOneWidget);
      expect(
        find.text('The refund window for this payment has ended.'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(RefundSheet),
          matching: find.text('Contact support'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a refunded payment has no refund button', (t) async {
      await _open(t);
      await _payment(t, 'p3');
      expect(find.byKey(const ValueKey('billing-refund')), findsNothing);
      expect(find.byKey(const ValueKey('billing-refund-why')), findsNothing);
    });

    testWidgets('a child is sent to the guardian', (t) async {
      await _open(t, configure: (d) => d.guardianOnly = true);
      await _payment(t, 'p1');
      await _tap(t, find.byKey(const ValueKey('billing-refund')));
      expect(find.textContaining('Only a guardian'), findsOneWidget);
      expect(find.byKey(const ValueKey('refund-preview')), findsNothing);
    });
  });

  group('reason, preview, confirm', () {
    testWidgets('the preview needs a reason', (t) async {
      await _open(t);
      await _payment(t, 'p1');
      await _tap(t, find.byKey(const ValueKey('billing-refund')));
      expect(find.text('The plan does not suit me'), findsOneWidget);
      final b = find.byKey(const ValueKey('refund-preview'));
      expect(t.widget<UsaydButton>(b).onPressed, isNull);
      await _tap(t, find.byKey(const ValueKey('refund-reason-plan')));
      expect(t.widget<UsaydButton>(b).onPressed, isNotNull);
    });

    testWidgets('shows what the server says, and asks nothing yet', (t) async {
      final data = await _open(t);
      await _toReview(t);
      expect(t.widget<Text>(_amount).data, contains('299'));
      expect(find.textContaining('Deduction'), findsOneWidget);
      expect(find.text('The credits that are left are cancelled.'), findsOne);
      expect(
        find.text('Lessons booked from today on are cancelled.'),
        findsOne,
      );
      expect(find.textContaining('3 to 5 working days'), findsOneWidget);
      expect(await t.runAsync(data.getRefunds), isEmpty);
    });

    testWidgets('confirming makes the request and shows where it is', (
      t,
    ) async {
      final data = await _open(t);
      await _toReview(t);
      await _tap(t, _confirm);
      expect(find.text('Your refund request was sent.'), findsOneWidget);
      expect(find.text('Requested'), findsWidgets);
      expect(await t.runAsync(data.getRefunds), hasLength(1));
      await _tap(t, find.text('Close'));
      expect(find.textContaining('Refund: Requested'), findsOneWidget);
    });

    testWidgets('a failed confirm changes nothing and can be retried', (
      t,
    ) async {
      final data = await _open(t);
      await _toReview(t);
      sl<FixtureScenario>().value = FixtureState.offline;
      await _tap(t, _confirm);
      expect(
        find.text("We couldn't send your request. Nothing changed."),
        findsOneWidget,
      );
      sl<FixtureScenario>().value = FixtureState.data;
      expect(await t.runAsync(data.getRefunds), isEmpty);
      await _tap(t, find.text('Retry'));
      expect(find.text('Your refund request was sent.'), findsOneWidget);
    });

    testWidgets('a preview that fails can be tried again', (t) async {
      await _open(t);
      await _payment(t, 'p1');
      await _tap(t, find.byKey(const ValueKey('billing-refund')));
      await _tap(t, find.byKey(const ValueKey('refund-reason-plan')));
      sl<FixtureScenario>().value = FixtureState.offline;
      await _tap(t, find.byKey(const ValueKey('refund-preview')));
      expect(find.text('Retry'), findsOneWidget);
      sl<FixtureScenario>().value = FixtureState.data;
      await _tap(t, find.text('Retry'));
      expect(find.byKey(const ValueKey('refund-preview')), findsOneWidget);
    });

    testWidgets('a preview that moved must be read again', (t) async {
      final data = await _open(t);
      await _toReview(t);
      data.changesOnConfirm = true;
      await _tap(t, _confirm);
      expect(find.text('This changed. Please read it again.'), findsOne);
      expect(t.widget<Text>(_amount).data, contains('289'));
      await _tap(t, find.text('Confirm'));
      await _tap(t, _confirm);
      expect(find.text('Your refund request was sent.'), findsOneWidget);
    });

    testWidgets('Change my answer goes back to the reasons', (t) async {
      await _open(t);
      await _toReview(t);
      await _tap(t, find.text('Change my answer'));
      expect(find.byKey(const ValueKey('refund-preview')), findsOneWidget);
    });
  });

  group('one open request per payment', () {
    testWidgets('a second tap shows the first, not a new form', (t) async {
      await _open(t, configure: (d) => d.existing = RefundStatus.underReview);
      expect(find.textContaining('Refund: Under review'), findsOneWidget);
      await _payment(t, 'p1');
      expect(find.byKey(const ValueKey('billing-refund')), findsNothing);
      expect(_status, findsOneWidget);
    });
  });

  group('every status', () {
    const labels = {
      RefundStatus.requested: 'Requested',
      RefundStatus.underReview: 'Under review',
      RefundStatus.approved: 'Approved',
      RefundStatus.rejected: 'Rejected',
      RefundStatus.paidOut: 'Paid out',
    };
    for (final e in labels.entries) {
      testWidgets(e.value, (t) async {
        await _open(t, configure: (d) => d.existing = e.key);
        await _payment(t, 'p1');
        expect(
          find.descendant(of: _status, matching: find.text(e.value)),
          findsOneWidget,
        );
        expect(
          find.textContaining('The lessons used are over the limit'),
          e.key == RefundStatus.rejected ? findsOneWidget : findsNothing,
        );
        expect(
          find.textContaining('Mada card'),
          e.key == RefundStatus.paidOut ? findsOneWidget : findsNothing,
        );
      });
    }
  });

  group('layout', () {
    testWidgets('large text does not overflow', (t) async {
      await _open(t);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await _toReview(t);
      expect(t.takeException(), isNull);
      expect(_confirm, findsOneWidget);
    });

    testWidgets('Arabic reads right to left', (t) async {
      await _open(t, locale: AppLocale.ar);
      await _toReview(t);
      expect(find.text('اطلب الاسترداد'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}

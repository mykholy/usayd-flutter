import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/guardian/data/datasources/guardian_remote_data_source.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/billing_screen.dart';
import 'package:usayd_flutter/features/subscription/presentation/child_money_gate.dart';

import '../../helpers/test_harness.dart';

/// USYD-783 · what a child sees where an adult would see Pay.

enum _Child { kids, minor }

late FixtureGuardianDataSource _source;

Future<void> _open(
  WidgetTester tester,
  _Child who, {
  GuardianAskStatus status = GuardianAskStatus.none,
  AppLocale locale = AppLocale.en,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
  bool flag = true,
  bool viaGate = false,
}) async {
  await TestHarness.pumpApp(
    tester,
    locale: locale,
    mode: who == _Child.kids ? InterfaceMode.kids : InterfaceMode.pro,
    minor: who == _Child.minor,
    breakpoint: breakpoint,
    beforeLaunch: () async {
      if (!flag) {
        await sl.unregister<FeatureFlags>();
        sl.registerSingleton<FeatureFlags>(
          const FeatureFlags(checkoutV1: true),
        );
      }
      _source = sl<GuardianRemoteDataSource>() as FixtureGuardianDataSource
        ..askStatus = status;
    },
  );
  final ctx = tester.element(find.byType(UsaydMobileScaffold).first);
  if (viaGate) {
    unawaited(
      Navigator.of(ctx, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => const ChildMoneyGate(child: BillingScreen()),
        ),
      ),
    );
  } else {
    GoRouter.of(ctx).go('/plans/plan-steady');
  }
  await tester.pumpAndSettle();
}

final _send = find.byKey(const ValueKey('ask-send'));
final _remind = find.byKey(const ValueKey('ask-remind'));

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(const ValueKey('ask-contact')),
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  for (final who in _Child.values) {
    for (final viaGate in [false, true]) {
      final where = viaGate ? 'money screen' : 'plan sheet';
      group('${who.name} · $where', () {
        testWidgets('asks for the guardian\'s e-mail, no price', (t) async {
          await _open(t, who, viaGate: viaGate);
          expect(find.text('Ask your guardian'), findsWidgets);
          expect(find.byKey(const ValueKey('ask-contact')), findsOneWidget);
          expect(find.textContaining('SAR'), findsNothing);
          expect(find.textContaining('Pay'), findsNothing);
        });

        testWidgets('an empty contact is asked for, nothing is sent', (
          t,
        ) async {
          await _open(t, who, viaGate: viaGate);
          await _tap(t, _send);
          expect(find.text("Enter your guardian's contact."), findsOneWidget);
          expect(_source.sentContacts, isEmpty);
        });

        testWidgets('sending shows pending, with a masked contact only', (
          t,
        ) async {
          await _open(t, who, viaGate: viaGate);
          await _type(t, 'guardian@mail.com');
          await _tap(t, _send);
          expect(find.text('Request sent'), findsOneWidget);
          expect(find.textContaining('g***@mail.com'), findsOneWidget);
          expect(find.textContaining('guardian@mail.com'), findsNothing);
          expect(_source.sentContacts, ['guardian@mail.com']);
          expect(_remind, findsOneWidget);
        });
      });
    }
  }

  group('the form', () {
    testWidgets('a text message asks for a phone number', (t) async {
      await _open(t, _Child.minor);
      await _tap(t, find.text('Text message'));
      expect(find.text("Your guardian's phone number"), findsOneWidget);
      await _type(t, 'abc');
      await _tap(t, _send);
      expect(find.text('Check the contact and try again.'), findsOneWidget);
      await _type(t, '+966501234567');
      await _tap(t, _send);
      expect(find.text('Request sent'), findsOneWidget);
      expect(_source.sentContacts, ['+966501234567']);
    });

    testWidgets('an e-mail that is not one is not sent', (t) async {
      await _open(t, _Child.minor);
      await _type(t, 'not-an-email');
      await _tap(t, _send);
      expect(find.text('Check the contact and try again.'), findsOneWidget);
      expect(_source.sentContacts, isEmpty);
    });

    testWidgets('a server failure can be retried', (t) async {
      await _open(t, _Child.minor);
      await _type(t, 'guardian@mail.com');
      sl<FixtureScenario>().value = FixtureState.error;
      await _tap(t, _send);
      expect(find.text('We could not send it. Try again.'), findsOneWidget);
      sl<FixtureScenario>().value = FixtureState.data;
      await _tap(t, find.byKey(const ValueKey('ask-retry')));
      await _tap(t, _send);
      expect(find.text('Request sent'), findsOneWidget);
    });
  });

  group('after it was sent', () {
    testWidgets('pending: Remind sends another and says so', (t) async {
      await _open(t, _Child.minor, status: GuardianAskStatus.pending);
      expect(find.text('Request sent'), findsOneWidget);
      expect(find.text('Remind my guardian'), findsOneWidget);
      await _tap(t, _remind);
      expect(find.text('Reminder sent.'), findsOneWidget);
      expect(_source.remindKeys, hasLength(1));
    });

    testWidgets('too soon: the server says so, the child waits', (t) async {
      await _open(t, _Child.minor, status: GuardianAskStatus.pending);
      _source.remindTooSoon = true;
      await _tap(t, _remind);
      expect(find.text('You can remind again a little later.'), findsOneWidget);
      expect(find.text('Request sent'), findsOneWidget);
    });

    testWidgets('approved: a good message, nothing to pay', (t) async {
      await _open(t, _Child.minor, status: GuardianAskStatus.approved);
      expect(find.text('Your guardian said yes'), findsOneWidget);
      expect(_remind, findsNothing);
      expect(find.textContaining('SAR'), findsNothing);
    });

    testWidgets('declined: kind, no reason, nothing to resend', (t) async {
      await _open(t, _Child.kids, status: GuardianAskStatus.declined);
      expect(find.text('Not for now'), findsOneWidget);
      expect(find.textContaining('keep learning'), findsOneWidget);
      expect(_remind, findsNothing);
      expect(find.textContaining('reason'), findsNothing);
    });

    testWidgets('expired: can be sent again', (t) async {
      await _open(t, _Child.minor, status: GuardianAskStatus.expired);
      expect(find.text('The request expired'), findsOneWidget);
      expect(find.text('Send it again'), findsOneWidget);
      expect(find.text('Remind my guardian'), findsNothing);
      await _tap(t, _remind);
      expect(find.text('Reminder sent.'), findsOneWidget);
    });

    testWidgets('the guardian answers: the child sees it next time', (t) async {
      await _open(t, _Child.minor, status: GuardianAskStatus.pending);
      await t.runAsync(
        () => sl<GuardianRemoteDataSource>().decide(
          token: 't',
          decisions: const {ConsentPurpose.lessons: true},
          proof: const GuardianProof('p'),
          declaration: const GuardianDeclaration(fullName: 'G', version: 'v'),
          idempotencyKey: 'k',
        ),
      );
      GoRouter.of(
        t.element(find.byType(UsaydMobileScaffold).first),
      ).go('/plans');
      await t.pumpAndSettle();
      GoRouter.of(
        t.element(find.byType(UsaydMobileScaffold).first),
      ).go('/plans/plan-steady');
      await t.pumpAndSettle();
      expect(find.text('Your guardian said yes'), findsOneWidget);
    });
  });

  group('while the owner has not approved minors (flag off)', () {
    testWidgets('the sheet only says to ask a guardian, with no form', (
      t,
    ) async {
      await _open(t, _Child.minor, flag: false);
      expect(find.text('Ask your guardian'), findsOneWidget);
      expect(find.byKey(const ValueKey('ask-contact')), findsNothing);
      expect(_send, findsNothing);
    });

    testWidgets('the money screen too', (t) async {
      await _open(t, _Child.kids, flag: false, viaGate: true);
      expect(find.byKey(const ValueKey('ask-contact')), findsNothing);
      expect(find.text('Ask your guardian'), findsWidgets);
    });
  });

  for (final locale in AppLocale.values) {
    testWidgets('text x2 at 360 px does not overflow · ${locale.name}', (
      t,
    ) async {
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(
        t,
        _Child.minor,
        locale: locale,
        breakpoint: ScreenBreakpoint.compactPhone,
        viaGate: true,
      );
      await _type(t, 'guardian@mail.com');
      await _tap(t, _send);
      expect(t.takeException(), isNull);
    });
  }
}

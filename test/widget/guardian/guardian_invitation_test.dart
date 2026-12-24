import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/auth/presentation/cubits/session_cubit.dart';
import 'package:usayd_flutter/features/guardian/data/datasources/guardian_remote_data_source.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';

import '../../helpers/test_harness.dart';

/// USYD-783 · the guardian opens the invitation link.

const _token = 'sample-secret-token';
final _link = AppRoute.guardianInvitation(_token);

late FixtureGuardianDataSource _source;

Future<void> _go(WidgetTester t, String path) async {
  GoRouter.of(t.element(find.byType(UsaydMobileScaffold).first)).go(path);
  await t.pumpAndSettle();
}

String _path(WidgetTester t) => GoRouter.of(
  t.element(find.byType(UsaydMobileScaffold).first),
).routerDelegate.currentConfiguration.uri.toString();

Future<void> _open(
  WidgetTester t, {
  String? role = 'learner',
  bool minor = false,
  InterfaceMode mode = InterfaceMode.pro,
  InvitationState state = InvitationState.sent,
  AppLocale locale = AppLocale.en,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
  bool goToLink = true,
}) async {
  await TestHarness.pumpApp(
    t,
    role: role,
    minor: minor,
    mode: mode,
    locale: locale,
    breakpoint: breakpoint,
    beforeLaunch: () {
      _source = sl<GuardianRemoteDataSource>() as FixtureGuardianDataSource
        ..invitationState = state;
    },
  );
  if (goToLink && role != null) await _go(t, _link);
}

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

/// Types the six digits into the code field.
Future<void> _code(WidgetTester t, String digits) async {
  await t.enterText(find.byType(EditableText).first, digits);
  await t.pumpAndSettle();
}

Future<void> _toDecide(WidgetTester t) async {
  await _tap(t, 'guardian-verify');
  await _code(t, _source.otpCode);
  await _tap(t, 'guardian-otp-verify');
}

Future<void> _choose(WidgetTester t, ConsentPurpose p, String label) async {
  final seg = find.byKey(ValueKey('guardian-choice-${p.name}'));
  await t.ensureVisible(seg);
  await t.tap(find.descendant(of: seg, matching: find.text(label)));
  await t.pumpAndSettle();
}

Future<void> _chooseAll(WidgetTester t, {String label = 'Allow'}) async {
  for (final p in ConsentPurpose.values) {
    await _choose(t, p, label);
  }
}

Future<void> _sign(WidgetTester t) async {
  final name = find.descendant(
    of: find.byKey(const ValueKey('guardian-name')),
    matching: find.byType(EditableText),
  );
  await t.ensureVisible(name);
  await t.enterText(name, 'Guardian Name');
  await t.pump();
  await t.ensureVisible(find.byKey(const ValueKey('guardian-agree')));
  await t.tap(find.byKey(const ValueKey('guardian-agree')));
  await t.pumpAndSettle();
}

bool _submitEnabled(WidgetTester t) {
  final b = t.widget<UsaydButton>(
    find.byKey(const ValueKey('guardian-submit')),
  );
  return b.onPressed != null;
}

void main() {
  group('the invitation', () {
    testWidgets('shows who the child is and what they would agree to', (
      t,
    ) async {
      await _open(t);
      expect(find.text('Approval for your child'), findsOneWidget);
      expect(
        find.text('Omar asked you to approve their lessons on Usayd Academy.'),
        findsOneWidget,
      );
      for (final p in ConsentPurpose.values) {
        expect(
          find.byKey(ValueKey('guardian-purpose-${p.name}')),
          findsOneWidget,
        );
      }
      expect(find.text('Policy version 2026-11'), findsWidgets);
      expect(find.textContaining('Open until'), findsOneWidget);
    });

    testWidgets('the token is never shown on screen', (t) async {
      await _open(t);
      expect(find.textContaining(_token), findsNothing);
      await _toDecide(t);
      expect(find.textContaining(_token), findsNothing);
    });

    testWidgets('an expired link says so and offers no decision', (t) async {
      await _open(t, state: InvitationState.expired);
      expect(find.text('This link has expired'), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-verify')), findsNothing);
    });

    testWidgets('an answered link says so', (t) async {
      await _open(t, state: InvitationState.decided);
      expect(find.text('Already answered'), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-verify')), findsNothing);
    });

    testWidgets('a failure can be retried', (t) async {
      await _open(t, goToLink: false);
      sl<FixtureScenario>().value = FixtureState.error;
      await _go(t, _link);
      expect(find.byKey(const ValueKey('guardian-failed')), findsOneWidget);
      sl<FixtureScenario>().value = FixtureState.data;
      await _tap(t, 'guardian-retry');
      expect(find.byKey(const ValueKey('guardian-intro')), findsOneWidget);
    });
  });

  group('the code', () {
    testWidgets('asks for a code sent to a masked contact', (t) async {
      await _open(t);
      await _tap(t, 'guardian-verify');
      expect(find.text('Enter the code'), findsOneWidget);
      expect(find.text('We sent a code to g***@mail.com.'), findsOneWidget);
      expect(_source.otpRequests, 1);
    });

    testWidgets('a wrong code is refused and stays on the code', (t) async {
      await _open(t);
      await _tap(t, 'guardian-verify');
      await _code(t, '000000');
      await _tap(t, 'guardian-otp-verify');
      expect(find.text('That code is not right.'), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-decide')), findsNothing);
    });

    testWidgets('the right code opens the decision', (t) async {
      await _open(t);
      await _toDecide(t);
      expect(find.byKey(const ValueKey('guardian-decide')), findsOneWidget);
    });

    testWidgets('the code can be sent again; too many is said plainly', (
      t,
    ) async {
      await _open(t);
      await _tap(t, 'guardian-verify');
      _source.otpTooMany = true;
      await _tap(t, 'guardian-otp-resend');
      expect(
        find.text('Too many codes. Try again in a moment.'),
        findsOneWidget,
      );
    });
  });

  group('the decision', () {
    testWidgets('nothing is chosen for the guardian', (t) async {
      await _open(t);
      await _toDecide(t);
      expect(find.text('Allow'), findsNWidgets(4));
      expect(find.text('Do not allow'), findsNWidgets(4));
      for (final p in ConsentPurpose.values) {
        final seg = t.widget<SegmentedControl<bool?>>(
          find.byKey(ValueKey('guardian-choice-${p.name}')),
        );
        expect(seg.selected, isNull, reason: '${p.name} must start unchosen');
      }
      expect(_submitEnabled(t), isFalse);
    });

    testWidgets('it opens only when everything is chosen and signed', (
      t,
    ) async {
      await _open(t);
      await _toDecide(t);
      await _sign(t);
      expect(_submitEnabled(t), isFalse);
      for (final p in ConsentPurpose.values.take(3)) {
        await _choose(t, p, 'Allow');
      }
      expect(_submitEnabled(t), isFalse);
      await _choose(t, ConsentPurpose.values.last, 'Do not allow');
      expect(_submitEnabled(t), isTrue);
    });

    testWidgets('the declaration text is the owner\'s, not invented', (
      t,
    ) async {
      await _open(t);
      await _toDecide(t);
      expect(
        find.byWidgetPredicate(
          (w) => w is ContentSlot && w.slotKey == 'guardian.declaration_text',
        ),
        findsOneWidget,
      );
    });

    testWidgets('sends what was chosen, and the child sees the answer', (
      t,
    ) async {
      await _open(t);
      _source.askStatus = GuardianAskStatus.pending;
      await _toDecide(t);
      await _choose(t, ConsentPurpose.lessons, 'Allow');
      await _choose(t, ConsentPurpose.recording, 'Do not allow');
      await _choose(t, ConsentPurpose.competitions, 'Do not allow');
      await _choose(t, ConsentPurpose.aiProcessing, 'Allow');
      await _sign(t);
      await _tap(t, 'guardian-submit');
      expect(find.byKey(const ValueKey('guardian-done')), findsOneWidget);
      expect(find.text('Thank you'), findsOneWidget);
      expect(_source.lastDecisions, {
        ConsentPurpose.lessons: true,
        ConsentPurpose.recording: false,
        ConsentPurpose.competitions: false,
        ConsentPurpose.aiProcessing: true,
      });
      expect(_source.lastDeclaration!.fullName, 'Guardian Name');
      expect(_source.decideKeys, hasLength(1));
      final ask = await t.runAsync(_source.getMyGuardianAsk);
      expect(ask!.status, GuardianAskStatus.approved);
    });

    testWidgets('declining everything says nothing was allowed', (t) async {
      await _open(t);
      _source.askStatus = GuardianAskStatus.pending;
      await _toDecide(t);
      await _chooseAll(t, label: 'Do not allow');
      await _sign(t);
      await _tap(t, 'guardian-submit');
      expect(
        find.text('Your decision was recorded. Nothing was allowed.'),
        findsOneWidget,
      );
      final ask = await t.runAsync(_source.getMyGuardianAsk);
      expect(ask!.status, GuardianAskStatus.declined);
    });

    testWidgets('answered somewhere else (409) says already answered', (
      t,
    ) async {
      await _open(t);
      await _toDecide(t);
      await _chooseAll(t);
      await _sign(t);
      _source.decisionConflicts = true;
      await _tap(t, 'guardian-submit');
      expect(find.text('Already answered'), findsOneWidget);
    });

    testWidgets('a failed send can be tried again with the same decision', (
      t,
    ) async {
      await _open(t);
      await _toDecide(t);
      await _chooseAll(t);
      await _sign(t);
      sl<FixtureScenario>().value = FixtureState.error;
      await _tap(t, 'guardian-submit');
      expect(find.byKey(const ValueKey('guardian-failed')), findsOneWidget);
      sl<FixtureScenario>().value = FixtureState.data;
      await _tap(t, 'guardian-retry');
      await _tap(t, 'guardian-submit');
      expect(find.byKey(const ValueKey('guardian-done')), findsOneWidget);
      expect(_source.decideKeys, hasLength(2));
      expect(_source.decideKeys[0], _source.decideKeys[1]);
    });
  });

  group('who can open it', () {
    for (final (name, mode, minor) in [
      ('a Kids profile', InterfaceMode.kids, false),
      ('a minor in limited mode', InterfaceMode.pro, true),
    ]) {
      testWidgets('$name is sent home: a child cannot consent for themselves', (
        t,
      ) async {
        await _open(t, mode: mode, minor: minor, goToLink: false);
        await _go(t, _link);
        expect(_path(t), isNot(contains('guardian')));
        expect(find.byKey(const ValueKey('guardian-verify')), findsNothing);
        expect(_source.otpRequests, 0);
      });
    }

    testWidgets('a teacher is sent home', (t) async {
      await _open(t, role: 'teacher', goToLink: false);
      await _go(t, _link);
      expect(_path(t), AppRoute.teacher);
    });

    testWidgets('signed out: sign in first, and the link is not in the URL', (
      t,
    ) async {
      await _open(t, role: null, goToLink: false);
      expect(_path(t), AppRoute.auth);
      GoRouter.of(t.element(find.byType(Scaffold).first)).go(_link);
      await t.pumpAndSettle();
      expect(_path(t), AppRoute.auth);
      expect(_path(t), isNot(contains(_token)));
    });

    testWidgets('after signing in the guardian comes back to the link', (
      t,
    ) async {
      await _open(t, role: null, goToLink: false);
      GoRouter.of(t.element(find.byType(Scaffold).first)).go(_link);
      await t.pumpAndSettle();
      sl<SessionCubit>().signedIn(
        const UserProfile(
          id: 7,
          name: 'Sample guardian',
          email: 'guardian@example.com',
          locale: 'en',
          country: 'SA',
          timezone: 'Asia/Riyadh',
          status: 'active',
        ),
      );
      await t.pumpAndSettle();
      expect(_path(t), _link);
      expect(find.byKey(const ValueKey('guardian-intro')), findsOneWidget);
      // Delivered once: a later pass through sign-in goes home.
      await _go(t, AppRoute.auth);
      expect(_path(t), AppRoute.home);
    });

    testWidgets('signing out on the link drops it for the next account', (
      t,
    ) async {
      await _open(t, role: null, goToLink: false);
      GoRouter.of(t.element(find.byType(Scaffold).first)).go(_link);
      await t.pumpAndSettle();
      const user = UserProfile(
        id: 7,
        name: 'Sample guardian',
        email: 'guardian@example.com',
        locale: 'en',
        country: 'SA',
        timezone: 'Asia/Riyadh',
        status: 'active',
      );
      sl<SessionCubit>().signedIn(user);
      await t.pumpAndSettle();
      expect(_path(t), _link);
      unawaited(sl<SessionCubit>().signOut());
      await t.pumpAndSettle();
      sl<SessionCubit>().signedIn(user);
      await t.pumpAndSettle();
      expect(_path(t), AppRoute.home);
    });
  });

  for (final locale in AppLocale.values) {
    testWidgets('text x2 at 360 px does not overflow · ${locale.name}', (
      t,
    ) async {
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(t, locale: locale, breakpoint: ScreenBreakpoint.compactPhone);
      expect(t.takeException(), isNull);
      await _tap(t, 'guardian-verify');
      expect(t.takeException(), isNull);
      await _code(t, _source.otpCode);
      await _tap(t, 'guardian-otp-verify');
      expect(t.takeException(), isNull);
      await _chooseAll(t, label: locale == AppLocale.en ? 'Allow' : 'أسمح');
      await _sign(t);
      expect(t.takeException(), isNull);
    });
  }
}

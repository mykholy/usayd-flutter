import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/config/user_preferences.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_renewal_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/auth/presentation/cubits/session_cubit.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/renewal_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/renewal_repository.dart';
import 'package:usayd_flutter/features/subscription/presentation/price_change_gate.dart';
import 'package:usayd_flutter/features/subscription/presentation/price_change_view.dart';

import '../../helpers/test_harness.dart';

FixtureRenewalDataSource get _data =>
    sl<RenewalRemoteDataSource>() as FixtureRenewalDataSource;

/// Opens the app as the sample server has it: a renewal at a new price.
Future<void> _launch(
  WidgetTester t, {
  AppLocale locale = AppLocale.en,
  InterfaceMode mode = InterfaceMode.pro,
  String? role = 'learner',
  bool flag = true,
  void Function(FixtureRenewalDataSource data)? configure,
}) => TestHarness.pumpApp(
  t,
  locale: locale,
  mode: mode,
  role: role,
  beforeLaunch: () async {
    (sl<BillingRemoteDataSource>() as FixtureBillingDataSource).status =
        BillingStatus.renewalDueSoon;
    configure?.call(_data);
    if (!flag) {
      await sl.unregister<FeatureFlags>();
      sl.registerSingleton<FeatureFlags>(const FeatureFlags());
    }
  },
);

/// What the next launch would find waiting on the server.
Future<bool> _waiting() async =>
    (await sl<RenewalRepository>().getRenewal()).priceChange != null;

final _notice = find.text('The renewal price is changing');
final _accept = find.byKey(const ValueKey('price-accept'));
final _turnOff = find.byKey(const ValueKey('price-turn-off'));

void main() {
  group('the notice blocks the app', () {
    testWidgets('shows old price, new price, date and reason', (t) async {
      await _launch(t);
      expect(_notice, findsOneWidget);
      expect(find.textContaining('Now:'), findsOneWidget);
      expect(find.textContaining('SAR'), findsWidgets);
      expect(
        find.descendant(
          of: find.byType(PriceChangeView),
          matching: find.textContaining('From '),
        ),
        findsOneWidget,
      );
      expect(find.text('The price list was updated.'), findsOneWidget);
      expect(
        find.textContaining('Please answer before you continue'),
        findsOneWidget,
      );
      expect(_accept, findsOneWidget);
      expect(_turnOff, findsOneWidget);
    });

    testWidgets('the back button does not close it', (t) async {
      await _launch(t);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(_notice, findsOneWidget);
    });

    testWidgets('a tap outside does not close it', (t) async {
      await _launch(t);
      await t.tapAt(const Offset(2, 2));
      await t.pumpAndSettle();
      expect(_notice, findsOneWidget);
    });

    testWidgets('the server keeps it until it is answered', (t) async {
      await _launch(t);
      expect(_notice, findsOneWidget);
      expect(await t.runAsync(_waiting), isTrue);
    });
  });

  group('answering', () {
    testWidgets('accept records the answer and opens the app', (t) async {
      await _launch(t);
      await t.tap(_accept);
      await t.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(_data.priceChangeAnswered, isTrue);
      expect(_data.autoRenew, isTrue);
      expect(find.byType(UsaydTabBar), findsOneWidget);
    });

    testWidgets('turn off renewal answers and switches it off', (t) async {
      await _launch(t);
      await t.tap(_turnOff);
      await t.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(_data.autoRenew, isFalse);
    });

    testWidgets('a language switch does not bring it back', (t) async {
      await _launch(t);
      await t.tap(find.byKey(const ValueKey('price-change-plan')));
      await t.pumpAndSettle();
      final prefs = sl<AppPreferencesCubit>();
      prefs.replace(
        const UserPreferences(
          locale: AppLocale.ar,
          themeMode: ThemeMode.light,
          interfaceMode: InterfaceMode.pro,
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('سعر التجديد سيتغيّر'), findsNothing);
      expect(_notice, findsNothing);
    });

    testWidgets('once answered, it is gone for good', (t) async {
      await _launch(t);
      await t.tap(_accept);
      await t.pumpAndSettle();
      expect(await t.runAsync(_waiting), isFalse);
    });

    testWidgets('a price that moved must be read again', (t) async {
      await _launch(t);
      _data.changesOnConfirm = true;
      await t.tap(_accept);
      await t.pumpAndSettle();
      expect(
        find.text('The price changed again. Please read it again.'),
        findsOneWidget,
      );
      expect(_data.priceChangeAnswered, isFalse);
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      await t.tap(_accept);
      await t.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(_data.priceChangeAnswered, isTrue);
    });

    testWidgets('a failure changes nothing and can be retried', (t) async {
      await _launch(t);
      sl<FixtureScenario>().value = FixtureState.offline;
      await t.tap(_accept);
      await t.pumpAndSettle();
      expect(
        find.text("We couldn't save your answer. Nothing changed."),
        findsOneWidget,
      );
      expect(_data.priceChangeAnswered, isFalse);
      sl<FixtureScenario>().value = FixtureState.data;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      await t.tap(_accept);
      await t.pumpAndSettle();
      expect(_data.priceChangeAnswered, isTrue);
    });
  });

  group('Change plan', () {
    testWidgets('shows only when the server allows it (D5)', (t) async {
      await _launch(t, configure: (d) => d.canChangePlan = false);
      expect(_notice, findsOneWidget);
      expect(find.byKey(const ValueKey('price-change-plan')), findsNothing);
    });

    testWidgets('leaves for this launch; the notice is not answered', (
      t,
    ) async {
      await _launch(t);
      await t.tap(find.byKey(const ValueKey('price-change-plan')));
      await t.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(_data.priceChangeAnswered, isFalse);
      expect(await t.runAsync(_waiting), isTrue);
    });
  });

  group('who sees it', () {
    testWidgets('nobody without checkout_v1', (t) async {
      await _launch(t, flag: false);
      expect(_notice, findsNothing);
    });

    testWidgets('not Kids', (t) async {
      await _launch(t, mode: InterfaceMode.kids);
      expect(_notice, findsNothing);
    });

    testWidgets('not teachers', (t) async {
      await _launch(t, role: 'teacher');
      expect(_notice, findsNothing);
    });

    testWidgets('not when nothing is waiting', (t) async {
      await _launch(t, configure: (d) => d.priceChangeAnswered = true);
      expect(_notice, findsNothing);
    });

    testWidgets('a server that cannot be reached does not lock the app', (
      t,
    ) async {
      await TestHarness.pumpApp(
        t,
        locale: AppLocale.en,
        state: FixtureState.offline,
        beforeLaunch: () => _data.priceChangeAnswered = false,
      );
      expect(_notice, findsNothing);
    });
  });

  group('eligibility', () {
    SessionValue session({
      SessionStatus status = SessionStatus.signedIn,
      String role = 'learner',
      bool minor = false,
    }) => SessionValue(
      status: status,
      user: UserProfile(
        id: 1,
        name: 'n',
        email: 'e',
        locale: 'ar',
        country: 'SA',
        timezone: 'Asia/Riyadh',
        status: 'active',
        role: role,
        isMinor: minor,
      ),
    );

    test('a signed-in learner', () {
      expect(priceNoticeApplies(session(), kids: false), isTrue);
    });
    test('not signed out or still starting', () {
      for (final s in [SessionStatus.signedOut, SessionStatus.bootstrapping]) {
        expect(priceNoticeApplies(session(status: s), kids: false), isFalse);
      }
    });
    test('not a teacher', () {
      expect(
        priceNoticeApplies(session(role: 'teacher'), kids: false),
        isFalse,
      );
    });
    test('not a child in limited mode', () {
      expect(priceNoticeApplies(session(minor: true), kids: false), isFalse);
    });
    test('not Kids mode', () {
      expect(priceNoticeApplies(session(), kids: true), isFalse);
    });
  });

  group('My subscription', () {
    Future<void> toBilling(WidgetTester t) async {
      await t.tap(find.byKey(const ValueKey('price-change-plan')));
      await t.pumpAndSettle();
      GoRouter.of(
        t.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.billing);
      await t.pumpAndSettle();
    }

    testWidgets('Review renewal opens the notice and can be closed', (t) async {
      await _launch(t);
      await toBilling(t);
      await t.ensureVisible(
        find.byKey(const ValueKey('billing-status-action')),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('billing-status-action')));
      await t.pumpAndSettle();
      expect(_notice, findsOneWidget);
      expect(
        find.textContaining('Please answer before you continue'),
        findsNothing,
      );
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(_data.priceChangeAnswered, isFalse);
    });

    testWidgets('answering there records it', (t) async {
      await _launch(t);
      await toBilling(t);
      await t.ensureVisible(
        find.byKey(const ValueKey('billing-status-action')),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('billing-status-action')));
      await t.pumpAndSettle();
      await t.tap(_accept);
      await t.pumpAndSettle();
      expect(_data.priceChangeAnswered, isTrue);
    });
  });

  group('layout', () {
    testWidgets('large text does not overflow', (t) async {
      await _launch(t);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(_notice, findsOneWidget);
    });

    testWidgets('Arabic reads right to left', (t) async {
      await _launch(t, locale: AppLocale.ar);
      expect(find.text('سعر التجديد سيتغيّر'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}

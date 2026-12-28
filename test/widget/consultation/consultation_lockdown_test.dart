import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/base/main_app.dart';
import 'package:usayd_flutter/core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/config/user_preferences.dart';

import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_auth_data_source.dart';
import 'package:usayd_flutter/features/consultation/presentation/consultation_gate.dart';
import 'package:usayd_flutter/features/consultation/presentation/consultation_teachers_screen.dart';
import '../../helpers/test_harness.dart';

/// USYD-795: a child never reaches the consultation journey, which shows
/// prices and ends in a payment. Two locks, each tested alone.

enum _Who { kids, minor }

final _routes = [
  AppRoute.consultation,
  AppRoute.consultationBook('teacher-1'),
  AppRoute.consultationPay,
  AppRoute.consultationDone,
  AppRoute.consultationMine,
];

Future<void> _open(WidgetTester t, _Who who) => TestHarness.pumpApp(
  t,
  locale: AppLocale.en,
  mode: who == _Who.kids ? InterfaceMode.kids : InterfaceMode.pro,
  minor: who == _Who.minor,
);

BuildContext _ctx(WidgetTester t) =>
    t.element(find.byType(UsaydMobileScaffold).first);

String _path(WidgetTester t) =>
    GoRouter.of(_ctx(t)).routerDelegate.currentConfiguration.uri.path;

void main() {
  for (final who in _Who.values) {
    group(who.name, () {
      for (final route in _routes) {
        testWidgets('route guard: $route leads home', (t) async {
          await _open(t, who);
          GoRouter.of(_ctx(t)).go(route);
          await t.pumpAndSettle();
          expect(
            _path(t),
            who == _Who.kids ? AppRoute.kidsToday : AppRoute.home,
          );
        });
      }

      testWidgets('gate alone: the screen is never built', (t) async {
        await _open(t, who);
        unawaited(
          Navigator.of(_ctx(t), rootNavigator: true).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  const ConsultationGate(child: ConsultationTeachersScreen()),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(find.byType(ConsultationTeachersScreen), findsNothing);
        expect(find.text('Consultations are not available here'), findsWidgets);
        expect(find.textContaining('SAR'), findsNothing);
      });

      testWidgets('Home offers no consultation', (t) async {
        await _open(t, who);
        expect(
          find.text('Book a consultation', skipOffstage: false),
          findsNothing,
        );
      });
    });
  }

  testWidgets('control: an adult sees the Home section and the teachers', (
    t,
  ) async {
    await TestHarness.pumpApp(t, locale: AppLocale.en);
    expect(
      find.text('Book a consultation', skipOffstage: false),
      findsOneWidget,
    );
    GoRouter.of(_ctx(t)).go(AppRoute.consultation);
    await t.pumpAndSettle();
    expect(_path(t), AppRoute.consultation);
    expect(find.byType(ConsultationTeachersScreen), findsOneWidget);
  });

  testWidgets('a teacher is sent home', (t) async {
    await TestHarness.pumpApp(t, locale: AppLocale.en, role: 'teacher');
    GoRouter.of(_ctx(t)).go(AppRoute.consultation);
    await t.pumpAndSettle();
    expect(_path(t), isNot(AppRoute.consultation));
    expect(find.byType(ConsultationTeachersScreen), findsNothing);
  });

  testWidgets('without the flag a deep link opens nothing', (t) async {
    TestHarness.reduceMotion(t);
    await TestHarness.configureFixtures(
      auth: FixtureAuthDataSource(startSignedIn: true),
      flags: const FeatureFlags(),
    );
    sl<AppPreferencesCubit>().replace(
      const UserPreferences(interfaceMode: InterfaceMode.pro),
    );
    await t.pumpWidget(const UsaydApp());
    await t.pump(const Duration(milliseconds: 900));
    await t.pumpAndSettle();
    final router = GoRouter.of(_ctx(t));
    for (final route in _routes) {
      router.go(route);
      await t.pumpAndSettle();
      expect(find.byType(ConsultationGate), findsNothing, reason: route);
      expect(find.byType(ConsultationTeachersScreen), findsNothing);
    }
  });
}

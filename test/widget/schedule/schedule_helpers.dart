import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_lesson_change_data_source.dart';
import 'package:usayd_flutter/features/schedule/data/datasources/lesson_change_remote_data_source.dart';

import '../../helpers/test_harness.dart';

/// Opens Schedule in the dev fixtures (flag on unless [flag] is false).
Future<FixtureLessonChangeDataSource> openSchedule(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  bool flag = true,
  void Function(FixtureLessonChangeDataSource data)? configure,
}) async {
  await TestHarness.pumpApp(tester, locale: locale);
  if (!flag) {
    await sl.unregister<FeatureFlags>();
    sl.registerSingleton<FeatureFlags>(const FeatureFlags());
  }
  final data =
      sl<LessonChangeRemoteDataSource>() as FixtureLessonChangeDataSource;
  configure?.call(data);
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.schedule);
  await tester.pumpAndSettle();
  return data;
}

Future<void> openManage(
  WidgetTester tester, {
  bool last = false,
  String label = 'Manage lesson',
}) async {
  final link = last ? find.text(label).last : find.text(label).first;
  // Mid-screen, clear of the bottom bar.
  await Scrollable.ensureVisible(tester.element(link), alignment: 0.4);
  await tester.pumpAndSettle();
  await tester.tap(link);
  await tester.pumpAndSettle();
}

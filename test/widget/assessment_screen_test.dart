import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_assessment_data_source.dart';
import 'package:usayd_flutter/features/assessment/data/assessment_data.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

import '../helpers/test_harness.dart';

Future<FixtureAssessmentDataSource> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  InterfaceMode mode = InterfaceMode.pro,
  bool done = false,
}) async {
  await TestHarness.pumpApp(tester, locale: locale, mode: mode);
  final source =
      sl<AssessmentRemoteDataSource>() as FixtureAssessmentDataSource;
  if (done) source.result = FixtureAssessmentDataSource.sampleResult;
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.assessment);
  await tester.pumpAndSettle();
  return source;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in AppLocale.values) {
    testWidgets('books from the first step (${locale.name})', (tester) async {
      final source = await _open(tester, locale: locale);
      await _tap(tester, 'assess-goal-hifz');
      await _tap(tester, 'assess-level-new');
      await _tap(tester, 'assess-language-ar');
      await _tap(tester, 'assess-show-times');
      await _tap(tester, 'assess-slot-a-1-16');
      await _tap(tester, 'assess-next');
      await _tap(tester, 'assess-next');
      await _tap(tester, 'assess-confirm');
      expect(find.byKey(const ValueKey('assess-booked')), findsOneWidget);
      expect(source.keys, hasLength(1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the result leads to its plan and teacher', (tester) async {
    await _open(tester, done: true);
    await _tap(tester, 'assess-subscribe');
    expect(sl<SubscribeDraft>().recommendedTeacher?.id, 't1');
  });

  testWidgets('a child is sent to their guardian', (tester) async {
    await _open(tester, mode: InterfaceMode.kids);
    expect(find.byKey(const ValueKey('assess-goal-hifz')), findsNothing);
    expect(find.textContaining('guardian'), findsOneWidget);
  });
}

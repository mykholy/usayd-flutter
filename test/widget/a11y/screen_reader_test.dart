import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../golden/golden_helpers.dart';
import '../../helpers/a11y_matrix.dart';

/// FR-MOB-005 screen-reader checks (USYD-259) on every implemented mobile
/// screen, Arabic and English, light and dark, at 320 and 390 px:
/// - every button and link has a tap action (TalkBack can activate it);
/// - every tap target has a label;
/// - every tap target meets the mode's minimum (`UsaydMode.minTarget`:
///   Professional 44 px, Kids 56 px).
/// Each guideline runs at the top of every screen and after every scroll
/// step. Text contrast is checked on the colour tokens instead
/// (`contrast_tokens_test.dart`): Flutter's pixel heuristic misreads short
/// labels over the gradient headers.
void main() {
  setUpAll(Goldens.loadAppFonts);

  for (final screens in matrixScreens) {
    final guidelines = <AccessibilityGuideline>[
      const ButtonsHaveTapActionGuideline(),
      labeledTapTargetGuideline,
      MinimumTapTargetGuideline(
        size: Size.square(screens.minTarget),
        link: 'docs/MOBILE_LAYOUT_AND_ACCESSIBILITY.md',
      ),
    ];
    for (final viewport in [MatrixViewport.w320, MatrixViewport.w390]) {
      for (final locale in AppLocale.values) {
        for (final theme in [ThemeMode.light, ThemeMode.dark]) {
          testWidgets('${screens.name} · ${viewport.size.width.toInt()} px · '
              '${locale.name} · ${theme.name}', (tester) async {
            final handle = tester.ensureSemantics();
            await pumpMatrixApp(
              tester,
              screens,
              viewport: viewport,
              locale: locale,
              theme: theme,
            );
            final failures = <String>[];
            Future<void> evaluate(String route) async {
              for (final g in guidelines) {
                final result = await g.evaluate(tester);
                if (!result.passed) failures.add('$route: ${result.reason}');
              }
            }

            for (final route in screens.routes) {
              await goTo(tester, route);
              await evaluate(route);
              await scrollEverything(tester, onStep: () => evaluate(route));
            }
            expect(failures.toSet(), isEmpty);
            handle.dispose();
          });
        }
      }
    }
  }

  group('the guidelines catch broken controls', () {
    Future<Evaluation> evaluate(
      WidgetTester tester,
      AccessibilityGuideline guideline,
      Widget control,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: control)),
        ),
      );
      final result = await guideline.evaluate(tester);
      handle.dispose();
      return result;
    }

    testWidgets('a button whose InkWell semantics were excluded', (
      tester,
    ) async {
      final result = await evaluate(
        tester,
        const ButtonsHaveTapActionGuideline(),
        Semantics(
          button: true,
          label: 'Join',
          excludeSemantics: true,
          child: InkWell(
            onTap: () {},
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      );
      expect(result.passed, isFalse);
      expect(result.reason, contains('"Join"'));
    });

    testWidgets('the same button with Semantics.onTap passes', (tester) async {
      void join() {}
      final result = await evaluate(
        tester,
        const ButtonsHaveTapActionGuideline(),
        Semantics(
          button: true,
          label: 'Join',
          onTap: join,
          excludeSemantics: true,
          child: InkWell(
            onTap: join,
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      );
      expect(result.passed, isTrue);
    });

    testWidgets('an icon-only control without a label', (tester) async {
      final result = await evaluate(
        tester,
        labeledTapTargetGuideline,
        IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
      );
      expect(result.passed, isFalse);
    });

    testWidgets('a 36 px target under the Professional 44 px minimum', (
      tester,
    ) async {
      final result = await evaluate(
        tester,
        const MinimumTapTargetGuideline(size: Size(44, 44), link: ''),
        Semantics(
          button: true,
          label: 'Dismiss',
          onTap: () {},
          child: const SizedBox(width: 80, height: 36),
        ),
      );
      expect(result.passed, isFalse);
    });
  });
}

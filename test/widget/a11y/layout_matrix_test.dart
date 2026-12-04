import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../golden/golden_helpers.dart';
import '../../helpers/a11y_matrix.dart';

/// FR-MOB-005 layout matrix (USYD-259): every implemented mobile screen at
/// 320 / 390 / 768 / 1440 px × Arabic (RTL) / English (LTR) × light / dark,
/// plus the text-scale boundary (1.3 and 2.0) on the two phone widths.
/// Real fonts are loaded, so glyph metrics are the shipped ones; every
/// scrollable is swept end to end, so lazily built rows are laid out too.
/// Any overflow or build error fails the test.
void main() {
  setUpAll(Goldens.loadAppFonts);

  Future<void> expectCleanLayout(
    WidgetTester tester,
    MatrixScreens screens, {
    required MatrixViewport viewport,
    required AppLocale locale,
    ThemeMode theme = ThemeMode.light,
    double textScale = 1,
  }) async {
    await pumpMatrixApp(
      tester,
      screens,
      viewport: viewport,
      locale: locale,
      theme: theme,
      textScale: textScale,
    );
    for (final route in screens.routes) {
      await goTo(tester, route);
      await scrollEverything(tester);
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason:
            '$route · ${viewport.size.width.toInt()} px · ${locale.name} · '
            '${theme.name} · text ×$textScale',
      );
    }
  }

  for (final screens in matrixScreens) {
    group('${screens.name} screens', () {
      for (final viewport in MatrixViewport.values) {
        for (final locale in AppLocale.values) {
          for (final theme in [ThemeMode.light, ThemeMode.dark]) {
            testWidgets(
              '${viewport.size.width.toInt()} px · ${locale.name} · '
              '${theme.name}',
              (tester) => expectCleanLayout(
                tester,
                screens,
                viewport: viewport,
                locale: locale,
                theme: theme,
              ),
            );
          }
        }
      }

      // Invalid-boundary cases: the narrowest phone at the largest text.
      for (final viewport in [MatrixViewport.w320, MatrixViewport.w390]) {
        for (final locale in AppLocale.values) {
          for (final textScale in [1.3, 2.0]) {
            testWidgets(
              '${viewport.size.width.toInt()} px · ${locale.name} · '
              'text ×$textScale',
              (tester) => expectCleanLayout(
                tester,
                screens,
                viewport: viewport,
                locale: locale,
                textScale: textScale,
              ),
            );
          }
        }
      }
    });
  }
}

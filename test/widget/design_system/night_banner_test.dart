import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/constants/asset_paths.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

/// USYD-790: the banner is a pastel panel on paper in light mode and the
/// night surface in dark mode.
void main() {
  const panel = Color(0xFFFFF3C4);
  const banner = NightBanner(
    title: 'Study companion',
    body: 'It suggests; your teacher decides.',
    illustration: UsaydAssets.spotAi,
    panel: panel,
  );

  testWidgets('light: the given pastel panel, no night surface', (
    tester,
  ) async {
    await TestHarness.pumpUsaydWidget(tester, banner, locale: AppLocale.en);
    expect(find.byType(NightSurface), findsNothing);
    final fills = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.color);
    expect(fills, contains(panel));
    expect(find.text('Study companion'), findsOneWidget);
  });

  testWidgets('dark: the night surface, not the panel', (tester) async {
    await TestHarness.pumpUsaydWidget(
      tester,
      banner,
      locale: AppLocale.en,
      brightness: Brightness.dark,
    );
    expect(find.byType(NightSurface), findsOneWidget);
    final fills = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.color);
    expect(fills, isNot(contains(panel)));
    expect(find.text('Study companion'), findsOneWidget);
  });
}

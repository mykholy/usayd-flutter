import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';

import '../../golden/golden_helpers.dart';
import '../../helpers/test_harness.dart';

/// USYD-791: light Kids is paper with a playful wallpaper and dark icons in
/// the status bar; dark Kids keeps the green night.
void main() {
  Future<void> kids(WidgetTester tester, ThemeMode theme) async {
    await TestHarness.pumpApp(
      tester,
      mode: InterfaceMode.kids,
      themeMode: theme,
      locale: AppLocale.en,
    );
    await Goldens.go(tester, AppRoute.kidsStars);
  }

  testWidgets('light Kids header is paper with dark status-bar icons', (
    tester,
  ) async {
    await kids(tester, ThemeMode.light);
    expect(find.byType(PaperSurface), findsWidgets);
    expect(find.byType(NightSurface), findsNothing);
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
    );
    expect(region.value, SystemUiOverlayStyle.dark);
  });

  testWidgets('dark Kids header stays night with light status-bar icons', (
    tester,
  ) async {
    await kids(tester, ThemeMode.dark);
    expect(find.byType(NightSurface), findsWidgets);
    expect(find.byType(PaperSurface), findsNothing);
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
    );
    expect(region.value, SystemUiOverlayStyle.light);
  });
}

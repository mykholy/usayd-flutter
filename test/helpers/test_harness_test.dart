import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/flavor_config.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/network/models/auth_tokens.dart';

import 'test_harness.dart';

void main() {
  group('TestHarness mocks', () {
    test('FlavorConfig initializes with test defaults', () {
      TestHarness.initFlavor();
      expect(FlavorConfig.instance.flavor, AppFlavor.dev);
    });

    test('mock token storage saves, reads and clears', () async {
      final storage = TestHarness.createMockTokenStorage();
      await storage.saveTokens(
        const AuthTokens(accessToken: 'a', refreshToken: 'r', expiresIn: 60),
      );
      expect((await storage.getTokens())?.accessToken, 'a');
      await storage.clearTokens();
      expect(await storage.getTokens(), isNull);
    });
  });

  group('pumpUsaydWidget', () {
    testWidgets('attaches Arabic RTL and the light tokens', (tester) async {
      await TestHarness.pumpUsaydWidget(tester, const Text('x'));
      final context = tester.element(find.text('x'));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(context.tokens.bgPage, UsaydColors.light.bgPage);
    });

    testWidgets('attaches dark tokens, English LTR and Kids mode', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        const Text('x'),
        brightness: Brightness.dark,
        locale: AppLocale.en,
        mode: InterfaceMode.kids,
      );
      final context = tester.element(find.text('x'));
      expect(Directionality.of(context), TextDirection.ltr);
      expect(context.tokens.bgPage, UsaydColors.dark.bgPage);
      expect(context.mode.minTarget, 56);
    });
  });
}

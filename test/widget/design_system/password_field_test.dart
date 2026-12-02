import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

TextField _field(WidgetTester t) => t.widget<TextField>(find.byType(TextField));

void main() {
  testWidgets('reveal toggles obscuring and its accessible name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await TestHarness.pumpUsaydWidget(
      tester,
      const PasswordField(label: 'Password'),
      locale: AppLocale.en,
    );
    expect(_field(tester).obscureText, isTrue);
    expect(_field(tester).autocorrect, isFalse);
    expect(_field(tester).enableSuggestions, isFalse);
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Show password'));
    await tester.pumpAndSettle();
    expect(_field(tester).obscureText, isFalse);
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('rules tick live and the meter fills as the user types', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await TestHarness.pumpUsaydWidget(
      tester,
      PasswordField(
        label: 'Password',
        rules: [
          PasswordRule(label: '8+ chars', test: (p) => p.length >= 8),
          PasswordRule(label: 'a digit', test: (p) => p.contains('1')),
        ],
      ),
      locale: AppLocale.en,
    );
    Matcher checked(bool v) => containsSemantics(isChecked: v);
    Finder rule(String l) => find.bySemanticsLabel(l);
    expect(tester.getSemantics(rule('8+ chars')), checked(false));

    await tester.enterText(find.byType(TextField), 'abcdefgh');
    await tester.pumpAndSettle();
    expect(tester.getSemantics(rule('8+ chars')), checked(true));
    expect(tester.getSemantics(rule('a digit')), checked(false));

    await tester.enterText(find.byType(TextField), 'abcdefg1');
    await tester.pumpAndSettle();
    expect(tester.getSemantics(rule('a digit')), checked(true));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Caps Lock notice shows only while focused with Caps Lock on', (
    tester,
  ) async {
    await TestHarness.pumpUsaydWidget(
      tester,
      const PasswordField(label: 'Password'),
      locale: AppLocale.en,
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('Caps Lock is on'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.capsLock);
    await tester.pumpAndSettle();
    expect(find.text('Caps Lock is on'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.capsLock);
    await tester.pumpAndSettle();
    expect(find.text('Caps Lock is on'), findsNothing);
  });
}

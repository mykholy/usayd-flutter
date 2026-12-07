import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

Future<void> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
}) async {
  await TestHarness.pumpApp(tester, role: 'learner', locale: locale);
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/c-maryam'));
  await tester.pumpAndSettle();
}

Finder _icon(IconData icon) =>
    find.byWidgetPredicate((w) => w is UsaydIcon && w.icon == icon);

/// The emoji key in the field (the keyboard key while the panel is open).
Future<void> _toggle(WidgetTester tester, {bool open = true}) async {
  await tester.tap(_icon(open ? UsaydIcons.smile : UsaydIcons.keyboard));
  await tester.pumpAndSettle();
}

/// [emoji] on the panel (26 pt), not a reaction or a message.
Finder _key(String emoji) => find.byWidgetPredicate(
  (w) => w is Text && w.data == emoji && w.style?.fontSize == 26,
);

String _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets('emoji go in, Delete takes one whole emoji, Send sends large', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    expect(_key('🤲'), findsNothing);
    await _toggle(tester);
    expect(_icon(UsaydIcons.keyboard), findsOneWidget);

    await tester.tap(_key('🤗'));
    await tester.tap(find.bySemanticsLabel('Hearts'));
    await tester.pumpAndSettle();
    await tester.tap(_key('❤️'));
    await tester.tap(_key('🤍'));
    await tester.pump();
    expect(_field(tester), '🤗❤️🤍');

    await tester.tap(_icon(UsaydIcons.delete));
    await tester.pump();
    expect(_field(tester), '🤗❤️');
    await tester.tap(_icon(UsaydIcons.delete));
    await tester.pump();
    expect(_field(tester), '🤗', reason: '❤️ is two code points, one emoji');

    await tester.tap(_icon(UsaydIcons.sendHorizontal));
    await tester.pumpAndSettle();
    expect(_field(tester), isEmpty);
    final sent = find.descendant(
      of: find.byType(ListView),
      matching: find.text('🤗'),
    );
    expect(tester.widget<Text>(sent).style?.fontSize, 44);
    expect(_key('😊'), findsNothing, reason: 'still on Hearts');
    expect(_key('💖'), findsOneWidget, reason: 'the panel stays open');
    semantics.dispose();
  });

  testWidgets('an emoji goes in where the cursor is', (tester) async {
    await _open(tester);
    await tester.enterText(find.byType(TextField), 'ab');
    final field = tester.widget<TextField>(find.byType(TextField));
    field.controller!.selection = const TextSelection.collapsed(offset: 1);
    await _toggle(tester);
    await tester.tap(_key('😊'));
    await tester.pump();
    expect(_field(tester), 'a😊b');
  });

  testWidgets('a tap in the field or Back brings the keyboard back', (
    tester,
  ) async {
    await _open(tester);
    await _toggle(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(_key('😊'), findsNothing);

    await _toggle(tester);
    expect(_key('😊'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_key('😊'), findsNothing, reason: 'Back closed the panel');
    expect(find.byType(TextField), findsOneWidget, reason: 'still here');
  });

  testWidgets('Arabic: the keys speak Arabic; Delete points the Arabic way', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, locale: AppLocale.ar);
    expect(find.bySemanticsLabel('الرموز التعبيرية'), findsOneWidget);
    await _toggle(tester);
    expect(find.bySemanticsLabel('لوحة المفاتيح'), findsOneWidget);
    expect(find.bySemanticsLabel('قلوب'), findsOneWidget);
    final flip = tester.widget<Transform>(
      find
          .ancestor(
            of: _icon(UsaydIcons.delete),
            matching: find.byType(Transform),
          )
          .first,
    );
    expect(flip.transform.storage.first, -1, reason: 'mirrored');
    semantics.dispose();
  });
}

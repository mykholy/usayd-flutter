import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/presentation/inbox_screen.dart';

import '../../helpers/a11y_matrix.dart';
import '../../helpers/test_harness.dart';

final _inbox = find.byType(InboxScreen);

/// The row of the conversation with [name] (its own semantics node).
Finder _row(String name) => find.byWidgetPredicate(
  (w) =>
      w is Semantics &&
      RegExp('^${RegExp.escape(name)}[,،]').hasMatch(w.properties.label ?? ''),
);

String _label(WidgetTester tester, String name) =>
    tester.widget<Semantics>(_row(name)).properties.label!;

Future<void> _openInbox(
  WidgetTester tester, {
  String role = 'learner',
  AppLocale locale = AppLocale.ar,
  ThemeMode theme = ThemeMode.light,
  FixtureState state = FixtureState.data,
}) async {
  await TestHarness.pumpApp(
    tester,
    role: role,
    locale: locale,
    themeMode: theme,
    state: state,
  );
  await goTo(tester, AppRoute.messages);
  expect(_inbox, findsOneWidget);
}

void main() {
  testWidgets('pinned first, then by last activity; rows read in full', (
    tester,
  ) async {
    await _openInbox(tester);
    final names = [
      'عبد الرحمن السيد',
      'مريم الشافعي',
      'خالد عبد العزيز',
      'فاطمة يوسف',
    ];
    final tops = [for (final n in names) tester.getTopLeft(_row(n)).dy];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(
      _label(tester, names.first),
      allOf(
        contains('معلّم التجويد'),
        contains('مثبّتة'),
        contains('متصل الآن'),
        contains('رسالتان غير مقروءتين'),
      ),
    );
    expect(
      _label(tester, 'مريم الشافعي'),
      allOf(contains('أنت: تلاوة'), contains('وصلت')),
    );
    expect(_label(tester, 'خالد عبد العزيز'), contains('مكتومة'));
  });

  testWidgets('English: kinds, times and delivery read in English', (
    tester,
  ) async {
    await _openInbox(tester, locale: AppLocale.en);
    expect(find.text('Messages'), findsWidgets);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(
      _label(tester, 'مريم الشافعي'),
      allOf(contains('You: Recitation'), contains('Delivered')),
    );
    expect(find.textContaining('Homework · Revise Al-Mulk'), findsOneWidget);
  });

  testWidgets('live: typing, a new message, then my message is read', (
    tester,
  ) async {
    await _openInbox(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('يكتب الآن…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('يكتب الآن…'), findsNothing);
    expect(find.textContaining('ملخص الحصة · ملخص حصة اليوم'), findsOneWidget);
    expect(_label(tester, 'عبد الرحمن السيد'), contains('٣ رسائل غير مقروءة'));
    await tester.pump(const Duration(seconds: 7));
    expect(_label(tester, 'مريم الشافعي'), contains('قُرئت'));
    expect(_label(tester, 'فاطمة يوسف'), contains('متصل الآن'));
  });

  testWidgets('opening a conversation reads it', (tester) async {
    await _openInbox(tester);
    await tester.tap(_row('عبد الرحمن السيد'));
    await tester.pumpAndSettle();
    expect(find.text('تُفتح المحادثة هنا في التحديث القادم.'), findsOne);
    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();
    expect(_label(tester, 'عبد الرحمن السيد'), isNot(contains('غير مقروءة')));
  });

  testWidgets('teachers see their learners', (tester) async {
    await _openInbox(tester, role: 'teacher', theme: ThemeMode.dark);
    expect(_row('يوسف عبد الله'), findsOneWidget);
    expect(_label(tester, 'ليلى إبراهيم'), contains('Thank you, teacher!'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the empty state', (tester) async {
    await _openInbox(tester, state: FixtureState.empty);
    expect(find.text('لا توجد محادثات بعد'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

const _task = 'احفظي الفاتحة مع مراجعة المدود';
const _passage = 'الفاتحة ١–٧';

Future<void> _open(
  WidgetTester tester,
  String conversation, {
  AppLocale locale = AppLocale.en,
  String role = 'learner',
}) async {
  await TestHarness.pumpApp(tester, role: role, locale: locale);
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/$conversation'));
  await tester.pumpAndSettle();
}

/// Scrolls the thread up (to older messages) until [finder] shows.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

/// The screen reader's [label] action on the bubble read as [bubble].
void _act(WidgetTester tester, Pattern bubble, String label) {
  tester.binding.pipelineOwner.semanticsOwner!.performAction(
    find.semantics.byLabel(bubble).evaluate().single.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
  );
}

void main() {
  testWidgets('the learner marks homework done, and back (USYD-768)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, 'c-fatima');
    await _scrollTo(tester, find.text(_task));
    expect(find.text('Due tomorrow'), findsOneWidget);
    final bubble = RegExp('^فاطمة يوسف, Homework · $_task, Due tomorrow,');
    expect(find.semantics.byLabel(bubble), findsOneWidget);

    await tester.ensureVisible(find.text('Mark as done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as done'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNWidgets(2), reason: 'the chip and button');
    expect(find.text('Due tomorrow'), findsNothing);
    final done = RegExp('^فاطمة يوسف, Homework · $_task, Done,');
    expect(find.semantics.byLabel(done), findsOneWidget);

    _act(tester, done, 'Mark as not done');
    await tester.pumpAndSettle();
    expect(find.text('Mark as done'), findsOneWidget);
    expect(find.text('Due tomorrow'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a passage opens as ayah slots, never the text (O-06)', (
    tester,
  ) async {
    await _open(tester, 'c-fatima');
    await _scrollTo(tester, find.text(_passage));
    expect(find.text('Surah 1 · ayat 1–7'), findsOneWidget);

    await tester.ensureVisible(find.text('Open passage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open passage'));
    await tester.pumpAndSettle();
    final reader = tester.widget<QuranReaderPlaceholder>(
      find.byType(QuranReaderPlaceholder),
    );
    expect(reader.surahName, _passage);
    expect(reader.ayahNumbers, [1, 2, 3, 4, 5, 6, 7]);
    expect(find.text('Qur’an passage'), findsNWidgets(2));
  });

  testWidgets('Arabic: the due day, the ayat in Arabic digits, the action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, 'c-fatima', locale: AppLocale.ar);
    await _scrollTo(tester, find.text(_task));
    expect(find.text('التسليم غدًا'), findsOneWidget);
    expect(find.text('تحديد كمنجز'), findsOneWidget);
    await _scrollTo(tester, find.text(_passage));
    expect(find.text('سورة ١ · الآيات ١–٧'), findsOneWidget);
    _act(tester, RegExp('^فاطمة يوسف، مقطع قرآني'), 'افتح المقطع');
    await tester.pumpAndSettle();
    expect(find.byType(QuranReaderPlaceholder), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the teacher sees the learner’s progress, without the button', (
    tester,
  ) async {
    await _open(tester, 'c-omar', role: 'teacher');
    expect(find.text('مراجعة جزء عمّ: النبأ والنازعات'), findsOneWidget);
    expect(find.text('Not done yet'), findsOneWidget);
    expect(find.text('Mark as done'), findsNothing);
  });
}

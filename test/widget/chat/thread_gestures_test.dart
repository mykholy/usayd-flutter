import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

const _theirs = 'ممتاز، وركّز على الوقف في الآية الخامسة';
const _praise = 'أحسنت، بارك الله فيك.';
final _field = find.byType(TextField);
final _replyBar = find.semantics.byLabel(RegExp('^ردًّا على '));

/// The bubble's own text, not a quote of it (quotes clip to two lines).
Finder _bubble(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.data == text && w.maxLines == null,
);

/// The quote of [text] inside a reply.
Finder _quote(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.data == text && w.maxLines == 2,
);

/// How many bubbles on screen showing [text] glow in lamp gold.
int _lit(String text) => [
  for (final e in _bubble(text).hitTestable().evaluate())
    if (((e.findAncestorWidgetOfExactType<AnimatedContainer>()?.decoration
                    as BoxDecoration?)
                ?.color
                ?.a ??
            0) >
        0)
      e,
].length;

/// The thread list's own scrollable (the composer field has one too).
Finder get _list => find
    .descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    )
    .first;

Future<void> _open(
  WidgetTester tester,
  String id, {
  String role = 'learner',
  AppLocale locale = AppLocale.ar,
}) async {
  await TestHarness.pumpApp(tester, role: role, locale: locale);
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/$id'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('swiping toward the reading end replies; a short one does not', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    // Arabic reads right to left: the swipe goes left.
    final home = tester.getCenter(_bubble(_theirs)).dx;
    await tester.drag(_bubble(_theirs), const Offset(-30, 0));
    await tester.pumpAndSettle();
    expect(_replyBar, findsNothing, reason: 'not far enough');
    await tester.drag(_bubble(_theirs), const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(_replyBar, findsNothing, reason: 'the wrong way');

    await tester.drag(_bubble(_theirs), const Offset(-90, 0));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel(RegExp('^ردًّا على مريم الشافعي')), findsOne);
    expect(
      tester.getCenter(_bubble(_theirs)).dx,
      home,
      reason: 'the bubble went back to its place',
    );
  });

  testWidgets('English swipes to the right', (tester) async {
    await _open(tester, 'c-khaled', locale: AppLocale.en);
    const theirs = 'No problem. Let’s catch up this week.';
    await tester.drag(_bubble(theirs), const Offset(90, 0));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel(RegExp('^Replying to ')), findsOne);
  });

  testWidgets('a tap on a quote climbs to the original and lights it', (
    tester,
  ) async {
    const old = 'لا تنسَ مراجعة المحفوظ قبل النوم';
    await _open(tester, 'c-maryam');
    // Far up in the older pages, reply to one of the teacher's lines.
    for (var i = 0; i < 4; i++) {
      await tester.drag(_list, const Offset(0, 700));
      await tester.pumpAndSettle();
    }
    await tester.longPress(_bubble(old).hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('رد'));
    await tester.pumpAndSettle();
    await tester.enterText(_field, 'سأراجعها');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('إرسال'));
    await tester.pumpAndSettle();
    expect(_bubble('سأراجعها').hitTestable(), findsOne, reason: 'at the end');
    expect(tester.state<ScrollableState>(_list).position.pixels, 0);
    expect(_lit(old), 0);

    await tester.tap(_quote(old));
    for (var i = 0; i < 40; i++) {
      await tester.pump();
    }
    expect(_lit(old), 1, reason: 'on screen and lit');
    expect(
      tester.state<ScrollableState>(_list).position.pixels,
      greaterThan(1000),
      reason: 'it climbed back up',
    );
    await tester.pump(const Duration(seconds: 2));
    expect(_lit(old), 0, reason: 'the glow fades');
  });

  testWidgets('a quote of a message gone for me says so', (tester) async {
    await _open(tester, 'c-maryam');
    await tester.longPress(_bubble(_theirs));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف لديّ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(_bubble(_theirs), findsNothing);

    await tester.tap(_quote(_theirs));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('الرسالة الأصلية غير متاحة.'), findsOneWidget);
  });

  testWidgets('screen readers: a reply offers “Show the original message”', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, 'c-maryam');
    final reply = tester.getSemantics(_bubble('حاضر'));
    final data = reply.getSemanticsData();
    expect(
      data.customSemanticsActionIds,
      contains(
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'عرض الرسالة الأصلية'),
        ),
      ),
    );
    final theirs = tester.getSemantics(_bubble(_theirs)).getSemanticsData();
    expect(
      theirs.customSemanticsActionIds,
      isNot(
        contains(
          CustomSemanticsAction.getIdentifier(
            const CustomSemanticsAction(label: 'عرض الرسالة الأصلية'),
          ),
        ),
      ),
      reason: 'not a reply',
    );
    semantics.dispose();
  });

  testWidgets('the teacher’s quick replies fill the field, not send', (
    tester,
  ) async {
    await _open(tester, 'c-yousef', role: 'teacher');
    expect(find.text(_praise), findsOneWidget);
    expect(find.bySemanticsLabel('ردود سريعة'), findsOneWidget);
    await tester.tap(find.text(_praise));
    await tester.pump();
    expect(tester.widget<TextField>(_field).controller!.text, _praise);
    expect(find.text(_praise), findsOneWidget, reason: 'only in the field');
    expect(find.bySemanticsLabel('إرسال'), findsOneWidget);
    expect(_bubble(_praise), findsNothing, reason: 'nothing went out');
  });

  testWidgets('learners get no quick replies', (tester) async {
    await _open(tester, 'c-maryam');
    expect(find.text(_praise), findsNothing);
    expect(find.bySemanticsLabel('ردود سريعة'), findsNothing);
  });
}

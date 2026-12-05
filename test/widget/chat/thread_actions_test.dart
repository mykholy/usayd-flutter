import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

/// The bubble's own text, not a quote of it (quotes clip to two lines).
Finder _bubble(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.data == text && w.maxLines == null,
);

/// The semantics node whose label starts with [start].
Finder _node(String start) => find.byWidgetPredicate(
  (w) => w is Semantics && (w.properties.label ?? '').startsWith(start),
);

String _label(WidgetTester tester, String start) =>
    tester.widget<Semantics>(_node(start).first).properties.label!;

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
  AppLocale locale = AppLocale.ar,
}) async {
  await TestHarness.pumpApp(tester, locale: locale);
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/$id'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a reply shows its quote and reads who it answers', (
    tester,
  ) async {
    const theirs = 'ممتاز، وركّز على الوقف في الآية الخامسة';
    await _open(tester, 'c-maryam');
    expect(find.text(theirs), findsNWidgets(2), reason: 'and in the quote');
    expect(_label(tester, 'أنت، حاضر'), contains('ردًّا على مريم الشافعي'));
    expect(
      _label(tester, 'أنت، إن شاء الله، بعد صلاة العصر'),
      contains('التفاعلات: محبة ١'),
    );
    expect(find.text('❤️'), findsOneWidget);
  });

  testWidgets('English: quotes, reactions and edits; a tap toggles mine', (
    tester,
  ) async {
    await _open(tester, 'c-abdelrahman', locale: AppLocale.en);
    const gotIt = 'Got it — I’ll practise the madd tonight.';
    await tester.scrollUntilVisible(_bubble(gotIt), 120, scrollable: _list);
    expect(
      _label(tester, 'You, $gotIt'),
      allOf(contains('Replying to عبد الرحمن السيد'), contains('Edited')),
    );
    expect(find.text('Edited'), findsOneWidget);

    const note = 'ممتاز! انتبه لمدّ «الرحمن» في الآية الثالثة.';
    await tester.scrollUntilVisible(_bubble(note), -120, scrollable: _list);
    expect(_label(tester, 'عبد الرحمن السيد, $note'), contains('Dua 1'));
    await tester.tap(find.text('🤲'));
    await tester.pumpAndSettle();
    expect(find.text('🤲'), findsNothing, reason: 'mine, taken back');
  });
}

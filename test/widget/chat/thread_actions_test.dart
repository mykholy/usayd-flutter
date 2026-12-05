import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';

import '../../helpers/test_harness.dart';

const _theirs = 'ممتاز، وركّز على الوقف في الآية الخامسة';
final _field = find.byType(TextField);

/// The bubble's own text, not a quote of it (quotes clip to two lines).
Finder _bubble(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.data == text && w.maxLines == null,
);

FixtureChatDataSource get _source =>
    sl<ChatRemoteDataSource>() as FixtureChatDataSource;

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

/// Long-presses the bubble showing [text] and picks [action] in the menu.
Future<void> _choose(WidgetTester tester, String text, String action) async {
  await tester.longPress(_bubble(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await tester.pump();
  await tester.tap(find.bySemanticsLabel('إرسال'));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('a reply shows its quote and reads who it answers', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    expect(find.text(_theirs), findsNWidgets(2), reason: 'and in the quote');
    expect(_label(tester, 'أنت، حاضر'), contains('ردًّا على مريم الشافعي'));
    expect(
      _label(tester, 'أنت، إن شاء الله، بعد صلاة العصر'),
      contains('التفاعلات: محبة ١'),
    );
    expect(find.text('❤️'), findsOneWidget);
  });

  testWidgets('the menu reacts; the reaction shows and reads under it', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    await tester.longPress(_bubble(_theirs));
    await tester.pumpAndSettle();
    expect(find.text('إبلاغ'), findsOneWidget, reason: 'their message');
    expect(find.text('تعديل'), findsNothing);
    await tester.tap(find.bySemanticsLabel('محبة'));
    await tester.pumpAndSettle();

    expect(find.text('❤️'), findsWidgets);
    expect(
      _label(tester, 'مريم الشافعي، $_theirs'),
      contains('التفاعلات: محبة ١'),
    );
  });

  testWidgets('reply: the quote waits above the field and travels', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    await _choose(tester, _theirs, 'رد');
    final bar = find.semantics.byLabel(RegExp('^ردًّا على مريم الشافعي'));
    expect(bar, findsOne);

    await _send(tester, 'حاضر يا أستاذة');
    expect(bar, findsNothing);
    expect(
      _label(tester, 'أنت، حاضر يا أستاذة'),
      contains('ردًّا على مريم الشافعي'),
    );
    expect(find.text(_theirs), findsNWidgets(3), reason: 'and in two quotes');
  });

  testWidgets('edit: the field holds my message and Save marks it', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    await _send(tester, 'سأرسل التلاوة');
    await _choose(tester, 'سأرسل التلاوة', 'تعديل');
    expect(tester.widget<TextField>(_field).controller!.text, 'سأرسل التلاوة');
    expect(find.semantics.byLabel(RegExp('^تعديل الرسالة')), findsOne);

    await tester.enterText(_field, 'سأرسل التلاوة بعد العصر');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('حفظ'));
    await tester.pumpAndSettle();
    expect(_label(tester, 'أنت، سأرسل التلاوة بعد العصر'), contains('معدّلة'));
    expect(find.text('معدّلة'), findsOneWidget);
    expect(tester.widget<TextField>(_field).controller!.text, isEmpty);
    expect(find.semantics.byLabel(RegExp('^تعديل الرسالة')), findsNothing);
  });

  testWidgets('copy puts the text on the clipboard and says so', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _open(tester, 'c-maryam');
    await _choose(tester, _theirs, 'نسخ');
    expect(copied, _theirs);
    expect(find.text('نُسخت الرسالة'), findsOneWidget);
  });

  testWidgets('delete for everyone asks, then leaves a deleted line', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    await _send(tester, 'رسالة خاطئة');
    await _choose(tester, 'رسالة خاطئة', 'حذف لدى الجميع');
    expect(find.text('حذف الرسالة لدى الجميع؟'), findsOneWidget);
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(find.text('رسالة خاطئة'), findsNothing);
    expect(find.text('حُذفت هذه الرسالة'), findsOneWidget);
    expect(_label(tester, 'أنت، حُذفت هذه الرسالة'), isNotEmpty);
  });

  testWidgets('report asks first and is only offered on theirs', (
    tester,
  ) async {
    await _open(tester, 'c-maryam');
    await tester.longPress(_bubble('حاضر'));
    await tester.pumpAndSettle();
    expect(find.text('إبلاغ'), findsNothing, reason: 'my own message');
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await _choose(tester, _theirs, 'إبلاغ');
    expect(find.text('الإبلاغ عن هذه الرسالة؟'), findsOneWidget);
    await tester.tap(find.text('إبلاغ'));
    await tester.pumpAndSettle();
    expect(_source.actions.reports.single.$1, 'c-maryam');
    expect(find.text('أُرسلت للمراجعة.'), findsOneWidget);
  });

  testWidgets('screen readers: long-press opens the menu, Reply acts', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, 'c-maryam');
    final node = tester.getSemantics(_bubble(_theirs));
    final data = node.getSemanticsData();
    expect(data.hasAction(SemanticsAction.longPress), isTrue);
    final owner = tester.binding.pipelineOwner.semanticsOwner!;
    owner.performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'رد'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel(RegExp('^ردًّا على مريم')), findsOne);

    owner.performAction(node.id, SemanticsAction.longPress);
    await tester.pumpAndSettle();
    expect(find.text('نسخ'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('English: quotes, reactions and edits; a tap toggles mine', (
    tester,
  ) async {
    await _open(tester, 'c-abdelrahman', locale: AppLocale.en);
    const gotIt = 'Got it — I’ll practise the madd tonight.';
    await tester.scrollUntilVisible(find.text(gotIt), 120, scrollable: _list);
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

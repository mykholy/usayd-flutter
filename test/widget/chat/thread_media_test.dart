import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/features/chat/presentation/widgets/message_summary.dart';

import '../../helpers/test_harness.dart';

const _file = 'جدول المراجعة الأسبوعي.pdf';
const _soon = 'Photos, videos and files open with the media integration.';

Future<void> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
}) async {
  await TestHarness.pumpApp(tester, role: 'learner', locale: locale);
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/c-fatima'));
  await tester.pumpAndSettle();
}

/// Scrolls the thread up (to older messages) until [finder] is in view.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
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
  testWidgets('a file shows its type, name and size; a tap explains', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    await _scrollTo(tester, find.text(_file));
    expect(find.text('240 KB · PDF'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget, reason: 'the badge');
    expect(
      find.semantics.byLabel(RegExp('^فاطمة يوسف, File, $_file, 240 KB,')),
      findsOneWidget,
    );

    await tester.tap(find.text(_file));
    await tester.pump();
    expect(find.text(_soon), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    semantics.dispose();
  });

  testWidgets('a video shows its length; a photo keeps its caption', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    await _scrollTo(tester, find.text('هذه صفحة الحفظ اليوم'));
    _act(tester, RegExp(r'^You, Photo · هذه صفحة الحفظ اليوم,'), 'View photo');
    await tester.pump();
    expect(find.text(_soon), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));

    await _scrollTo(tester, find.text('شرح مخارج الحروف'));
    expect(find.text('1:12'), findsOneWidget);
    _act(
      tester,
      RegExp(r'^فاطمة يوسف, Video · شرح مخارج الحروف · 1:12,'),
      'Play video',
    );
    await tester.pump();
    expect(find.text(_soon), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    semantics.dispose();
  });

  testWidgets('one to three emoji show large, without a bubble', (
    tester,
  ) async {
    await _open(tester);
    await _scrollTo(tester, find.text('🤍🤲'));
    expect(tester.widget<Text>(find.text('🤍🤲')).style?.fontSize, 44);
    final boxes = find.ancestor(
      of: find.text('🤍🤲'),
      matching: find.byType(DecoratedBox),
    );
    final shaped = tester
        .widgetList<DecoratedBox>(boxes)
        .where((b) => b.decoration is ShapeDecoration);
    expect(shaped, isEmpty, reason: 'no bubble shape around it');
  });

  testWidgets('Arabic sizes use Arabic digits and units', (tester) async {
    await _open(tester, locale: AppLocale.ar);
    await _scrollTo(tester, find.text(_file));
    expect(find.text('٢٤٠ ك.ب · PDF'), findsOneWidget);
    final context = tester.element(find.text(_file));
    expect(chatFileSize(context, 1870000), '١٫٨ م.ب');
    expect(chatFileSize(context, 1024 * 1024), '١ م.ب');
    expect(chatFileSize(context, 512), '٥١٢ بايت');
  });
}

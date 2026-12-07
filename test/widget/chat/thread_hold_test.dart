import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_recorder.dart';
import 'package:usayd_flutter/features/chat/domain/chat_recorder.dart';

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

FixtureChatRecorder get _recorder => sl<ChatRecorder>() as FixtureChatRecorder;

/// Puts a finger on the mic and holds it until recording starts. Not
/// settled: the dot breathes and the clock runs while recording.
Future<TestGesture> _hold(
  WidgetTester tester, {
  String mic = 'Voice note',
}) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.bySemanticsLabel(mic)),
  );
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 20));
  await tester.pump();
  return gesture;
}

void main() {
  testWidgets('holding the mic records; letting go sends (USYD-768)', (
    tester,
  ) async {
    await _open(tester);
    final finger = await _hold(tester);
    expect(find.text('Slide to cancel'), findsOneWidget);
    expect(_icon(UsaydIcons.lock), findsOneWidget, reason: 'the lock hint');
    expect(_icon(UsaydIcons.trash2), findsNothing, reason: 'no Delete key');
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('0:02'), findsOneWidget);

    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('Slide to cancel'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('0:02'), findsOneWidget, reason: 'the voice note');
    expect(_recorder.kept, 1);
  });

  testWidgets('sliding toward the start edge throws it away', (tester) async {
    await _open(tester);
    final finger = await _hold(tester);
    await tester.pump(const Duration(seconds: 1));
    await finger.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(find.text('Slide to cancel'), findsOneWidget, reason: 'not yet');
    await finger.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(find.text('Recording deleted.'), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
    expect((_recorder.kept, _recorder.dropped), (0, 1));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Arabic: the start edge is the right', (tester) async {
    await _open(tester, locale: AppLocale.ar);
    final finger = await _hold(tester, mic: 'رسالة صوتية');
    expect(find.text('اسحب للإلغاء'), findsOneWidget);
    await finger.moveBy(const Offset(-130, 0));
    await tester.pump();
    expect(_recorder.dropped, 0, reason: 'the left is the end edge');
    await finger.moveBy(const Offset(260, 0));
    await tester.pump();
    expect(find.text('حُذف التسجيل.'), findsOneWidget);
    await finger.up();
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('sliding up locks it: letting go keeps recording', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    final finger = await _hold(tester);
    await finger.moveBy(const Offset(0, -90));
    await tester.pump();
    expect(_icon(UsaydIcons.trash2), findsOneWidget, reason: 'locked');
    expect(find.text('Slide to cancel'), findsNothing);
    await finger.up();
    await tester.pump(const Duration(seconds: 2));
    expect(find.bySemanticsLabel('Recording a voice message'), findsOneWidget);
    expect(_recorder.kept, 0, reason: 'still recording');

    await tester.tap(find.bySemanticsLabel('Send voice message'));
    await tester.pumpAndSettle();
    expect(_recorder.kept, 1);
    semantics.dispose();
  });

  testWidgets('letting go within a second sends nothing', (tester) async {
    await _open(tester);
    final finger = await _hold(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await finger.up();
    await tester.pump();
    expect(
      find.text('Too short to send. Tap the mic, speak, then tap Send.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}

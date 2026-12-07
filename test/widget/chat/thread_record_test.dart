import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_recorder.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_recorder_unavailable.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:usayd_flutter/features/chat/domain/chat_recorder.dart';

import '../../helpers/test_harness.dart';

Future<void> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  ChatRecorder? recorder,
}) async {
  await TestHarness.pumpApp(tester, role: 'learner', locale: locale);
  if (recorder != null) {
    await sl.unregister<ChatRecorder>();
    sl.registerSingleton<ChatRecorder>(recorder);
  }
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/c-maryam'));
  await tester.pumpAndSettle();
}

Finder _icon(IconData icon) =>
    find.byWidgetPredicate((w) => w is UsaydIcon && w.icon == icon);

FixtureChatRecorder get _recorder => sl<ChatRecorder>() as FixtureChatRecorder;

/// Taps the mic and lets the recording start. Not settled: the dot
/// breathes and the clock runs while recording.
Future<void> _record(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Voice note'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('the mic records; Send sends the voice note (USYD-768)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    final mic = tester.getSemantics(find.bySemanticsLabel('Voice note'));
    expect(mic.hint, 'Starts recording');
    await tester.tap(_icon(UsaydIcons.smile));
    await tester.pumpAndSettle();

    await _record(tester);
    expect(find.byType(TextField), findsNothing, reason: 'the bar instead');
    expect(_icon(UsaydIcons.keyboard), findsNothing, reason: 'panel closed');
    final bar = find.bySemanticsLabel('Recording a voice message');
    expect(bar, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2800));
    expect(find.text('0:03'), findsOneWidget);
    expect(tester.getSemantics(bar).value, '0:03');

    await tester.tap(find.bySemanticsLabel('Send voice message'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget, reason: 'the field again');
    expect(find.text('0:03'), findsOneWidget, reason: 'the voice note');
    expect(_recorder.kept, 1);
    final source = sl<ChatRemoteDataSource>() as FixtureChatDataSource;
    expect(source.actions.uploads.single.name, 'voice-1.m4a');
    semantics.dispose();
  });

  testWidgets('Delete or Back throws the recording away', (tester) async {
    await _open(tester);
    await _record(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(_icon(UsaydIcons.trash2));
    await tester.pump();
    expect(find.text('Recording deleted.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await _record(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget, reason: 'still here');
    expect((_recorder.kept, _recorder.dropped), (0, 2));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('under a second is not sent; at 5:00 it goes by itself', (
    tester,
  ) async {
    await _open(tester);
    await _record(tester);
    await tester.tap(_icon(UsaydIcons.sendHorizontal));
    await tester.pump();
    expect(
      find.text('Too short to send. Tap the mic, speak, then tap Send.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 4));

    await _record(tester);
    await tester.pump(const Duration(minutes: 5));
    await tester.pump();
    expect(
      find.text('Voice messages stop at 5:00, so this one was sent.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.text('5:00'), findsOneWidget, reason: 'the voice note');
    expect(_recorder.kept, 2);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('production says voice messages are coming', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, recorder: const UnavailableChatRecorder());
    final mic = find.bySemanticsLabel('Voice note');
    expect(
      tester.getSemantics(mic).hint,
      'Voice messages are coming in an update soon.',
    );
    await tester.tap(mic);
    await tester.pump();
    expect(
      find.text('Voice messages are coming in an update soon.'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsOneWidget, reason: 'no recording');
    await tester.pump(const Duration(seconds: 4));
    semantics.dispose();
  });

  testWidgets('Arabic: the bar speaks Arabic, in Arabic digits', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, locale: AppLocale.ar);
    await tester.tap(find.bySemanticsLabel('رسالة صوتية'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('٠:٠٢'), findsOneWidget);
    expect(find.bySemanticsLabel('جارٍ تسجيل رسالة صوتية'), findsOneWidget);
    expect(find.bySemanticsLabel('إرسال الرسالة الصوتية'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('حذف التسجيل'));
    await tester.pump();
    expect(find.text('حُذف التسجيل.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    semantics.dispose();
  });
}

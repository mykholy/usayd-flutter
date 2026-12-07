import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_playback_unavailable.dart';
import 'package:usayd_flutter/features/chat/domain/chat_playback.dart';
import 'package:usayd_flutter/features/chat/presentation/widgets/chat_waveform.dart';

import '../../helpers/test_harness.dart';

/// Fatima's last message: my 0:19 voice note (USYD-768 samples).
final _voice = find.semantics.byLabel(RegExp(r'^You, Voice note\b[^,]*0:19,'));

Future<void> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  ChatPlayback? player,
}) async {
  await TestHarness.pumpApp(tester, role: 'learner', locale: locale);
  if (player != null) {
    await sl.unregister<ChatPlayback>();
    sl.registerSingleton<ChatPlayback>(player);
  }
  final context = tester.element(find.byType(Scaffold).first);
  unawaited(GoRouter.of(context).push('/messages/c-fatima'));
  await tester.pumpAndSettle();
}

/// Runs the screen reader's [label] action on the voice note.
void _act(WidgetTester tester, String label) {
  tester.binding.pipelineOwner.semanticsOwner!.performAction(
    _voice.evaluate().single.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
  );
}

String _label(WidgetTester tester) => _voice.evaluate().single.label;

/// The lowest of [finder] on screen: the newest message's.
Finder _lowest(WidgetTester tester, Finder finder) {
  var best = 0;
  for (var i = 1; i < finder.evaluate().length; i++) {
    if (tester.getCenter(finder.at(i)).dy >
        tester.getCenter(finder.at(best)).dy) {
      best = i;
    }
  }
  return finder.at(best);
}

Finder _icon(IconData icon) =>
    find.byWidgetPredicate((w) => w is UsaydIcon && w.icon == icon);

void main() {
  testWidgets('a voice note plays, pauses, speeds up and ends at rest', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    expect(_label(tester), isNot(contains(' of ')));

    _act(tester, 'Play');
    await tester.pump(const Duration(seconds: 2));
    expect(_label(tester), contains('0:02 of 0:19'));
    expect(find.text('0:02'), findsOneWidget);

    _act(tester, 'Pause');
    await tester.pump(const Duration(seconds: 3));
    expect(_label(tester), contains('0:02 of 0:19'), reason: 'paused');

    _act(tester, 'Speed 1×');
    await tester.pump();
    expect(find.text('1.5×'), findsWidgets);
    _act(tester, 'Speed 1.5×');
    await tester.pump();
    expect(find.text('2×'), findsWidgets);

    _act(tester, 'Play');
    await tester.pump(const Duration(seconds: 9));
    expect(_label(tester), isNot(contains(' of ')), reason: 'ended');
    expect(find.text('0:19'), findsWidgets);
    semantics.dispose();
  });

  testWidgets('a tap plays; a tap on the bars jumps there', (tester) async {
    await _open(tester);
    await tester.tap(_lowest(tester, _icon(UsaydIcons.play)));
    await tester.pump(const Duration(seconds: 1));
    expect(_icon(UsaydIcons.pause), findsOneWidget);

    final bars = _lowest(tester, find.byType(ChatWaveform));
    await tester.tapAt(tester.getCenter(bars));
    await tester.pump();
    // Half of Fatima's 0:42 reply, the newest message.
    expect(find.text('0:21'), findsOneWidget);

    await tester.tap(_icon(UsaydIcons.pause));
    await tester.pump();
    expect(_icon(UsaydIcons.pause), findsNothing);
  });

  testWidgets('the graded recitation shows its passage, grade and notes', (
    tester,
  ) async {
    await _open(tester);
    await tester.scrollUntilVisible(
      find.text('ممتاز'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text("Teacher's grade"), findsOneWidget);
    expect(find.text('المدّ المتصل'), findsOneWidget);
    expect(find.text('الغنّة'), findsOneWidget);
    expect(
      find.text('Recitation, الفاتحة ١–٧'),
      findsOneWidget,
      reason: 'the passage shows once, in the card',
    );
  });

  testWidgets('without a player (production) a tap explains why', (
    tester,
  ) async {
    await _open(tester, player: const UnavailableChatPlayback());
    await tester.tap(_lowest(tester, _icon(UsaydIcons.play)));
    await tester.pump();
    expect(
      find.text('Playback arrives with the audio integration.'),
      findsOneWidget,
    );
    expect(_icon(UsaydIcons.pause), findsNothing);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Arabic: the actions speak Arabic; closing stops playback', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, locale: AppLocale.ar);
    final voice = find.semantics.byLabel(RegExp(r'^أنت، رسالة صوتية'));
    final node = voice.evaluate().single;
    final ids = node.getSemanticsData().customSemanticsActionIds!;
    expect(
      ids,
      contains(
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'تشغيل'),
        ),
      ),
    );
    tester.binding.pipelineOwner.semanticsOwner!.performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'تشغيل'),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(sl<ChatPlayback>().state.playing, isTrue);

    final context = tester.element(find.byType(Scaffold).last);
    GoRouter.of(context).pop();
    await tester.pumpAndSettle();
    expect(sl<ChatPlayback>().state.messageId, isNull);
    semantics.dispose();
  });
}

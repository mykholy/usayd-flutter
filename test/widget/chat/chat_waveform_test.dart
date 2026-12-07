import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/features/chat/presentation/widgets/chat_waveform.dart';

Future<List<double>> _seeks(WidgetTester tester, TextDirection dir) async {
  final seeks = <double>[];
  await tester.pumpWidget(
    Directionality(
      textDirection: dir,
      child: Center(
        child: SizedBox(
          width: 200,
          child: ChatWaveform(
            bars: const [0.2, 0.9, 0.5],
            progress: 0.5,
            played: const Color(0xFFE0A030),
            rest: const Color(0xFF888888),
            onSeek: seeks.add,
          ),
        ),
      ),
    ),
  );
  final box = tester.getRect(find.byType(ChatWaveform));
  await tester.tapAt(Offset(box.left + 50, box.center.dy));
  await tester.tapAt(Offset(box.right - 20, box.center.dy));
  return seeks;
}

void main() {
  testWidgets('a tap seeks from the reading start (USYD-768)', (tester) async {
    expect(await _seeks(tester, TextDirection.ltr), [0.25, 0.9]);
    final rtl = await _seeks(tester, TextDirection.rtl);
    expect(rtl[0], closeTo(0.75, 1e-9), reason: 'Arabic starts on the right');
    expect(rtl[1], closeTo(0.1, 1e-9));
  });

  testWidgets('it is silent for screen readers and keeps its height', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 120,
            child: ChatWaveform(
              bars: [],
              progress: 0,
              played: Color(0xFFE0A030),
              rest: Color(0xFF888888),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ChatWaveform)), const Size(120, 28));
    expect(find.semantics.byAction(SemanticsAction.tap), findsNothing);
    semantics.dispose();
  });
}

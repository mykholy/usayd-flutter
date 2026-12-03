import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';

import '../../helpers/test_harness.dart';

const _label = 'Slide to join lesson';

Future<int Function()> _pump(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  InterfaceMode mode = InterfaceMode.pro,
  Future<void> Function()? action,
}) async {
  var confirmed = 0;
  await TestHarness.pumpUsaydWidget(
    tester,
    SizedBox(
      width: 360,
      child: SlideToConfirm(
        label: _label,
        onConfirm: () async {
          confirmed++;
          await action?.call();
        },
      ),
    ),
    locale: locale,
    mode: mode,
  );
  return () => confirmed;
}

Finder get _slide => find.byType(SlideToConfirm);

void main() {
  testWidgets('partial drag resets and does not confirm', (tester) async {
    final count = await _pump(tester);
    await tester.drag(_slide, const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(count(), 0);
    expect(find.text(_label), findsOneWidget);
  });

  testWidgets('full drag (≥ 90 %) confirms once', (tester) async {
    final count = await _pump(tester);
    await tester.drag(_slide, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(count(), 1);
    expect(find.text('Confirmed'), findsOneWidget);
  });

  testWidgets('RTL: thumb travels right → left', (tester) async {
    final count = await _pump(tester, locale: AppLocale.ar);
    await tester.drag(_slide, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(count(), 0, reason: 'dragging right is backwards in RTL');
    await tester.drag(_slide, const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(count(), 1);
  });

  testWidgets('single tap only arms and announces', (tester) async {
    final count = await _pump(tester);
    await tester.tap(_slide);
    await tester.pump();
    expect(count(), 0);
    expect(find.text('Press again to confirm'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('second tap within 5 s confirms', (tester) async {
    final count = await _pump(tester);
    await tester.tap(_slide);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(_slide);
    await tester.pumpAndSettle();
    expect(count(), 1);
  });

  testWidgets('arm times out after 5 s', (tester) async {
    final count = await _pump(tester);
    await tester.tap(_slide);
    await tester.pump(const Duration(seconds: 5, milliseconds: 100));
    expect(find.text(_label), findsOneWidget);
    await tester.tap(_slide);
    await tester.pump();
    expect(count(), 0, reason: 'after timeout a tap arms again');
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('Esc disarms; Enter twice confirms', (tester) async {
    final count = await _pump(tester);
    await tester.tap(_slide);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text(_label), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(count(), 1);
  });

  testWidgets('pending action ignores further input', (tester) async {
    final gate = Future<void>.delayed(const Duration(seconds: 1));
    final count = await _pump(tester, action: () => gate);
    await tester.drag(_slide, const Offset(400, 0));
    await tester.pump();
    await tester.tap(_slide);
    await tester.tap(_slide);
    await tester.pump(const Duration(seconds: 2));
    expect(count(), 1);
  });

  testWidgets('failed action returns to start with the label', (tester) async {
    await _pump(tester, action: () async => throw StateError('x'));
    await tester.drag(_slide, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text(_label), findsOneWidget);
  });

  testWidgets('semantics: button, label, hint and tap action', (tester) async {
    final handle = tester.ensureSemantics();
    final count = await _pump(tester);
    expect(
      tester.getSemantics(_slide),
      matchesSemantics(
        label: _label,
        hint: 'Slide to confirm, or tap twice',
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
      ),
    );
    final node = tester.getSemantics(_slide);
    tester.binding.pipelineOwner.semanticsOwner!.performAction(
      node.id,
      SemanticsAction.tap,
    );
    await tester.pump();
    tester.binding.pipelineOwner.semanticsOwner!.performAction(
      node.id,
      SemanticsAction.tap,
    );
    await tester.pumpAndSettle();
    expect(count(), 1);
    handle.dispose();
  });

  testWidgets('disabled: no swipe-invite chevrons and no confirm', (
    tester,
  ) async {
    var confirmed = 0;
    await TestHarness.pumpUsaydWidget(
      tester,
      SizedBox(
        width: 360,
        child: SlideToConfirm(
          label: _label,
          tone: SlideToConfirmTone.lamp,
          disabledReason: 'Opens ten minutes before',
          onConfirm: () async => confirmed++,
        ),
      ),
      locale: AppLocale.en,
    );
    expect(find.byIcon(UsaydIcons.chevronRight), findsNothing);
    await tester.drag(_slide, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(confirmed, 0);
    expect(find.text(_label), findsOneWidget);
  });
}

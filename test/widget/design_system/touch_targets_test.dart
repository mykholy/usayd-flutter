import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';

import '../../helpers/test_harness.dart';

/// FR-MOB-005 (USYD-259): screen-reader activation and touch targets of the
/// shared controls, and the narrow-row boundary of the lantern week.
void main() {
  group('screen readers can activate the controls', () {
    testWidgets('UsaydButton', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await TestHarness.pumpUsaydWidget(
        tester,
        UsaydButton(label: 'Join', onPressed: () => taps++),
      );
      tester.semantics.tap(find.semantics.byLabel('Join'));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('a disabled UsaydButton exposes no tap action', (tester) async {
      final handle = tester.ensureSemantics();
      await TestHarness.pumpUsaydWidget(
        tester,
        UsaydButton(
          label: 'Join',
          onPressed: () {},
          disabledReason: 'Opens 10 minutes before the lesson',
        ),
      );
      expect(
        () => tester.semantics.tap(find.semantics.byLabel('Join')),
        throwsA(isA<StateError>()),
      );
      handle.dispose();
    });

    testWidgets('GlassIconButton', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await TestHarness.pumpUsaydWidget(
        tester,
        GlassIconButton(
          icon: UsaydIcons.moon,
          label: 'Dark mode',
          onPressed: () => taps++,
        ),
      );
      tester.semantics.tap(find.semantics.byLabel('Dark mode'));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('tab bar items', (tester) async {
      final handle = tester.ensureSemantics();
      int? tapped;
      await TestHarness.pumpUsaydWidget(
        tester,
        UsaydTabBar(
          items: const [
            UsaydTabItem(icon: UsaydIcons.house, label: 'Today'),
            UsaydTabItem(icon: UsaydIcons.star, label: 'Stars'),
          ],
          currentIndex: 0,
          onTap: (i) => tapped = i,
        ),
      );
      tester.semantics.tap(find.semantics.byLabel('Stars'));
      expect(tapped, 1);
      handle.dispose();
    });
  });

  group('touch targets', () {
    testWidgets('a 36 px sm button is a 44 px target, hit in its margin', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await TestHarness.pumpUsaydWidget(
        tester,
        Center(
          child: UsaydButton(
            label: 'Dismiss',
            size: UsaydButtonSize.sm,
            onPressed: () => taps++,
          ),
        ),
      );
      final node = tester.getSemantics(find.byType(UsaydButton));
      expect(node.rect.height, greaterThanOrEqualTo(44));
      final visual = tester.getRect(
        find
            .descendant(
              of: find.byType(UsaydButton),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(visual.height, lessThan(44));
      await tester.tapAt(Offset(visual.center.dx, visual.top - 3));
      expect(taps, 1, reason: 'a tap in the target margin counts');
      await tester.tap(find.text('Dismiss'));
      expect(taps, 2, reason: 'a tap on the button fires once');
      handle.dispose();
    });

    testWidgets('a 44 px glass circle is a 56 px target in Kids mode', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await TestHarness.pumpUsaydWidget(
        tester,
        Center(
          child: GlassIconButton(
            icon: UsaydIcons.moon,
            label: 'Dark mode',
            onPressed: () {},
          ),
        ),
        mode: InterfaceMode.kids,
      );
      final node = tester.getSemantics(find.byType(GlassIconButton));
      expect(node.rect.size, const Size.square(56));
      handle.dispose();
    });

    testWidgets('a 44 px glass circle is a 48 px target, hit on its ring', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await TestHarness.pumpUsaydWidget(
        tester,
        Center(
          child: GlassIconButton(
            icon: UsaydIcons.moon,
            label: 'Dark mode',
            onPressed: () => taps++,
          ),
        ),
      );
      final node = tester.getSemantics(find.byType(GlassIconButton));
      expect(node.rect.size, const Size.square(48));
      final box = tester.getRect(find.byType(GlassIconButton));
      await tester.tapAt(Offset(box.left + 1, box.center.dy));
      expect(taps, 1, reason: 'the ring outside the circle counts');
      await tester.tap(find.byType(GlassIconButton));
      expect(taps, 2, reason: 'a tap on the circle fires once');
      handle.dispose();
    });

    for (final (mode, min) in [
      (InterfaceMode.kids, 56.0),
      (InterfaceMode.pro, 44.0),
    ]) {
      testWidgets('tab items meet the ${mode.name} minimum ($min px)', (
        tester,
      ) async {
        await TestHarness.pumpUsaydWidget(
          tester,
          UsaydTabBar(
            items: const [
              UsaydTabItem(icon: UsaydIcons.house, label: 'Mission'),
              UsaydTabItem(icon: UsaydIcons.star, label: 'Stars'),
            ],
            currentIndex: 0,
            onTap: (_) {},
          ),
          mode: mode,
        );
        for (final item in tester.widgetList(find.byType(InkWell))) {
          final size = tester.getSize(find.byWidget(item));
          expect(size.height, greaterThanOrEqualTo(min));
        }
      });
    }
  });

  group('lantern week', () {
    final days = [
      for (var i = 0; i < 7; i++) LanternDay(label: 'Sat', lit: i < 3),
    ];

    testWidgets('fits a 246 px row (320 px phone) without overflow', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        SizedBox(
          width: 246,
          child: LanternWeek(days: days, caption: '3 days'),
        ),
        mode: InterfaceMode.kids,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the full 36 px lanterns when there is room', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        SizedBox(
          width: 340,
          child: LanternWeek(days: days, caption: '3 days'),
        ),
        mode: InterfaceMode.kids,
      );
      for (final box in tester.widgetList(find.byType(FittedBox))) {
        expect(
          tester.getSize(find.byWidget(box)).width,
          greaterThanOrEqualTo(36),
        );
      }
    });
  });
}

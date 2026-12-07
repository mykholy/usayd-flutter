import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/shared/screen_state/screen_state.dart';
import 'package:usayd_flutter/shared/screen_state/screen_state_view.dart';

import '../../helpers/test_harness.dart';

/// USYD-759: one shimmer per skeleton, direction, presets and the reveal.
void main() {
  const start = ValueKey('start');
  const end = ValueKey('end');

  /// Two side-by-side blocks under one shimmer, 400 pt wide.
  Widget pair() => const Align(
    alignment: AlignmentDirectional.topStart,
    child: SizedBox(
      width: 400,
      child: Shimmer(
        child: Row(
          children: [
            SkeletonBlock(key: start, width: 200, height: 40, radius: 0),
            SkeletonBlock(key: end, width: 200, height: 40, radius: 0),
          ],
        ),
      ),
    ),
  );

  ShimmerState shimmer(WidgetTester tester) =>
      tester.state<ShimmerState>(find.byType(Shimmer));

  /// Brightness of the painted block centres, read from the shimmer's layer.
  Future<(double, double)> brightness(WidgetTester tester) async {
    final layer = find.descendant(
      of: find.byType(Shimmer),
      matching: find.byType(RepaintBoundary),
    );
    final box = tester.renderObject<RenderRepaintBoundary>(layer.first);
    final origin = tester.getTopLeft(layer.first);
    final bytes = await tester.runAsync(() async {
      final image = await box.toImage();
      return image.toByteData(format: ui.ImageByteFormat.rawRgba);
    });
    double at(Finder f) {
      final p = tester.getCenter(f) - origin;
      final i = (p.dy.round() * box.size.width.round() + p.dx.round()) * 4;
      final r = bytes!.getUint8(i), g = bytes.getUint8(i + 1);
      final b = bytes.getUint8(i + 2);
      return 0.299 * r + 0.587 * g + 0.114 * b;
    }

    return (at(find.byKey(start)), at(find.byKey(end)));
  }

  for (final locale in AppLocale.values) {
    testWidgets('${locale.name}: the wave starts at the reading start', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        pair(),
        locale: locale,
        motion: true,
        settle: false,
      );
      for (var i = 0; i < 80 && (shimmer(tester).crest ?? 0) < 0.25; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(shimmer(tester).crest, inInclusiveRange(0.25, 0.4));
      final (lead, trail) = await brightness(tester);
      expect(lead, greaterThan(trail + 4), reason: 'the start block is lit');
      final startX = tester.getCenter(find.byKey(start)).dx;
      final endX = tester.getCenter(find.byKey(end)).dx;
      expect(
        startX < endX,
        locale == AppLocale.en,
        reason: 'the start is the right in Arabic',
      );
    });
  }

  testWidgets('it rests between passes, then sweeps again', (tester) async {
    await TestHarness.pumpUsaydWidget(
      tester,
      pair(),
      motion: true,
      settle: false,
    );
    final seen = <bool>[];
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      seen.add(shimmer(tester).crest != null);
    }
    final rests = seen.indexOf(false);
    expect(rests, greaterThan(0), reason: 'it sweeps, then rests');
    expect(seen.sublist(rests).contains(true), isTrue, reason: 'and again');
  });

  testWidgets('reduced motion: still, flat and nothing ticking', (
    tester,
  ) async {
    await TestHarness.pumpUsaydWidget(tester, pair());
    expect(shimmer(tester).crest, isNull);
    expect(tester.binding.hasScheduledFrame, isFalse);
    final (lead, trail) = await brightness(tester);
    expect(lead, trail);
  });

  testWidgets('a skeleton has one shimmer; a lone block brings its own', (
    tester,
  ) async {
    await TestHarness.pumpUsaydWidget(
      tester,
      const SkeletonView(layout: SkeletonLayout.today),
    );
    expect(find.byType(Shimmer), findsOneWidget);
    expect(find.byType(SkeletonBlock).evaluate().length, greaterThan(20));

    await TestHarness.pumpUsaydWidget(tester, const SkeletonBlock(width: 80));
    expect(find.byType(Shimmer), findsOneWidget);
  });

  for (final mode in InterfaceMode.values) {
    for (final layout in SkeletonLayout.values) {
      testWidgets('${mode.name} · ${layout.name}: fits 360 pt and is '
          'announced once', (tester) async {
        final semantics = tester.ensureSemantics();
        await TestHarness.pumpUsaydWidget(
          tester,
          Padding(
            padding: const EdgeInsets.all(UsaydSpace.gutter),
            child: SkeletonView(layout: layout),
          ),
          mode: mode,
          locale: AppLocale.en,
          breakpoint: ScreenBreakpoint.compactPhone,
        );
        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('Loading…'), findsOneWidget);
        semantics.dispose();
      });
    }
  }

  for (final (mode, size) in [
    (InterfaceMode.pro, 40.0),
    (InterfaceMode.kids, 50.0),
  ]) {
    testWidgets('${mode.name}: the row avatar is $size pt', (tester) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        const SkeletonRow(),
        mode: mode,
      );
      expect(tester.getSize(find.byType(SkeletonBlock).first).width, size);
    });
  }

  group('reveal', () {
    final state = ValueNotifier<ScreenState<String>>(const ScreenLoading());
    setUp(() => state.value = const ScreenLoading());

    Widget view() => ValueListenableBuilder(
      valueListenable: state,
      builder: (context, s, _) => ScreenStateView<String>(
        state: s,
        onRetry: () {},
        data: (text) => Text(text),
      ),
    );

    testWidgets('the skeleton cross-fades into the content in place', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        view(),
        motion: true,
        settle: false,
      );
      final top = tester.getTopLeft(find.byType(SkeletonView));
      state.value = const ScreenData('Loaded');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.byType(SkeletonView), findsOneWidget, reason: 'leaving');
      expect(find.text('Loaded'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Loaded')).dy,
        moreOrLessEquals(top.dy, epsilon: 8),
        reason: 'it rises the last few points into place',
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(SkeletonView), findsNothing);
      expect(tester.getTopLeft(find.text('Loaded')).dy, top.dy);
    });

    testWidgets('a refresh keeps the content and shows no skeleton', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        view(),
        motion: true,
        settle: false,
      );
      state.value = const ScreenData('Loaded');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final text = tester.element(find.text('Loaded'));
      state.value = const ScreenLoading('Loaded');
      await tester.pump();
      expect(find.byType(SkeletonView), findsNothing);
      expect(tester.element(find.text('Loaded')), same(text));
    });

    testWidgets('reduced motion swaps at once', (tester) async {
      await TestHarness.pumpUsaydWidget(tester, view());
      state.value = const ScreenData('Loaded');
      await tester.pump();
      expect(find.byType(SkeletonView), findsNothing);
      expect(find.byType(AnimatedSwitcher), findsNothing);
      expect(find.text('Loaded'), findsOneWidget);
    });
  });

  testWidgets('Today loads with its own shape and a Night hero', (
    tester,
  ) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      state: FixtureState.loading,
    );
    final body = tester.widget<SkeletonView>(find.byType(SkeletonView));
    expect(body.layout, SkeletonLayout.today);
    final tones = tester
        .widgetList<Shimmer>(find.byType(Shimmer))
        .map((s) => s.tone);
    expect(tones, containsAll([SkeletonTone.surface, SkeletonTone.night]));
    expect(find.bySemanticsLabel('Loading…'), findsOneWidget);
  });
}

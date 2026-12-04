import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/constants/asset_paths.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';

import '../../helpers/a11y_matrix.dart';
import '../../helpers/test_harness.dart';

/// FR-MOB-005 low-end devices (USYD-259):
/// - with reduce motion on (the OS setting, also the low-power path) no
///   screen keeps an animation ticking once it settles, so an idle screen
///   draws no frames;
/// - the night-header photo is decoded at screen width, not at its full
///   1280 × 1707 size.
void main() {
  group('reduce motion: idle screens draw no frames', () {
    for (final screens in matrixScreens) {
      testWidgets(screens.name, (tester) async {
        await pumpMatrixApp(tester, screens, viewport: MatrixViewport.w390);
        for (final route in screens.routes) {
          await goTo(tester, route);
          expect(tester.binding.hasScheduledFrame, isFalse, reason: route);
        }
      });
    }

    testWidgets('control: with motion on, the shimmer keeps ticking', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        const SkeletonBlock(width: 120),
        motion: true,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('control: with reduce motion, the shimmer is static', (
      tester,
    ) async {
      await TestHarness.pumpUsaydWidget(
        tester,
        const SkeletonBlock(width: 120),
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('night-header photo decode size', () {
    ResizeImage decodedPhoto(WidgetTester tester) {
      final box = tester.widget<DecoratedBox>(
        find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).image != null,
        ),
      );
      return (box.decoration as BoxDecoration).image!.image as ResizeImage;
    }

    for (final breakpoint in [
      ScreenBreakpoint.compactPhone,
      ScreenBreakpoint.standardPhone,
    ]) {
      testWidgets('${breakpoint.name}: screen width in physical pixels', (
        tester,
      ) async {
        await TestHarness.pumpUsaydWidget(
          tester,
          const NightSurface(
            photo: AssetImage(UsaydAssets.photoAzharCourtyard),
            child: SizedBox(height: 120),
          ),
          breakpoint: breakpoint,
          settle: false,
        );
        final photo = decodedPhoto(tester);
        expect(photo.width, breakpoint.physicalSize.width.ceil());
        expect(photo.height, isNull, reason: 'aspect ratio is kept');
        expect(photo.allowUpscaling, isFalse);
      });
    }
  });
}

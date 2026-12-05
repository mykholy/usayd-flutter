import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';

import 'test_harness.dart';

/// FR-MOB-005 / USYD-259: the viewports, screens and sweeps shared by the
/// layout matrix and the screen-reader tests.

/// Logical viewports: the smallest supported phone, a standard phone, a
/// tablet and a desktop-size window.
enum MatrixViewport {
  w320(Size(320, 568)),
  w390(Size(390, 844)),
  w768(Size(768, 1024)),
  w1440(Size(1440, 900));

  const MatrixViewport(this.size);

  final Size size;
}

/// The screens one account reaches, visited in one pumped app.
class MatrixScreens {
  const MatrixScreens(this.name, this.role, this.mode, this.routes);

  final String name;

  /// Signed-in role, or null when signed out.
  final String? role;
  final InterfaceMode mode;
  final List<String> routes;

  /// The mode's minimum touch target (`UsaydMode.minTarget`).
  double get minTarget => mode == InterfaceMode.kids
      ? UsaydMode.kids.minTarget
      : UsaydMode.pro.minTarget;
}

/// Every implemented mobile screen, grouped by account.
final matrixScreens = [
  MatrixScreens('learner', 'learner', InterfaceMode.pro, [
    AppRoute.home,
    AppRoute.memory, // UX-MOBILE-005
    AppRoute.schedule,
    AppRoute.competition,
    AppRoute.settings,
    AppRoute.coach,
    AppRoute.classroom('lesson-b1'),
    AppRoute.exam('attempt-sample'),
    AppRoute.appStyle,
    AppRoute.region,
    AppRoute.teacherProfile('teacher-1'),
    AppRoute.web(WebDestination.booking),
    AppRoute.messages, // UX-CHAT-001 (chatV1, design preview)
    AppRoute.chatThread('c-abdelrahman'), // UX-CHAT-002
  ]),
  const MatrixScreens('kids', 'learner', InterfaceMode.kids, [
    AppRoute.kidsToday,
    AppRoute.kidsPath, // UX-MOBILE-K05
    AppRoute.kidsStars,
    AppRoute.kidsMe,
  ]),
  MatrixScreens('teacher', 'teacher', InterfaceMode.pro, [
    AppRoute.teacher,
    AppRoute.teacherReportDue,
    AppRoute.teacherSettings,
    AppRoute.messages,
    AppRoute.chatThread('c-yousef'),
  ]),
  MatrixScreens('signed-out', null, InterfaceMode.pro, [
    AppRoute.auth,
    AppRoute.register,
    AppRoute.verifyContact('learner@example.com'),
  ]),
];

/// Pumps the app for [screens] at [viewport] with [textScale] (reduced
/// motion, fixtures).
Future<void> pumpMatrixApp(
  WidgetTester tester,
  MatrixScreens screens, {
  required MatrixViewport viewport,
  AppLocale locale = AppLocale.ar,
  ThemeMode theme = ThemeMode.light,
  double textScale = 1,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await TestHarness.pumpApp(
    tester,
    role: screens.role,
    mode: screens.mode,
    locale: locale,
    themeMode: theme,
  );
  tester.view.physicalSize = viewport.size * 2;
  tester.view.devicePixelRatio = 2;
  await tester.pumpAndSettle();
}

/// Opens [route] with the app router and lets it settle. Some screens
/// (the chat thread) have their own scaffold, so any one will do.
Future<void> goTo(WidgetTester tester, String route) async {
  final ctx = tester.element(find.byType(Scaffold).first);
  GoRouter.of(ctx).go(route);
  await tester.pumpAndSettle();
}

/// Scrolls every scrollable on screen (and those it reveals, such as
/// horizontal rails) end to end, so lazily built rows are laid out too.
/// [onStep] runs after every scroll step.
Future<void> scrollEverything(
  WidgetTester tester, {
  Future<void> Function()? onStep,
}) async {
  final done = <ScrollPosition>{};
  var steps = 0;
  Iterable<ScrollPosition> fresh() => tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .map((s) => s.position)
      .where((p) => !done.contains(p) && p.hasContentDimensions)
      .toList();

  Future<void> sweep(ScrollPosition p) async {
    done.add(p);
    while (steps++ < 400) {
      for (final q in fresh()) {
        await sweep(q);
      }
      if (!p.hasContentDimensions || p.pixels >= p.maxScrollExtent - 0.5) {
        return;
      }
      p.jumpTo(
        math.min(p.pixels + p.viewportDimension * 0.8, p.maxScrollExtent),
      );
      await tester.pump();
      await onStep?.call();
    }
  }

  for (final p in fresh()) {
    await sweep(p);
  }
}

/// Screen readers activate a control through its semantics tap action. A
/// `Semantics(button: true, excludeSemantics: true, child: InkWell(…))`
/// drops the InkWell's action: TalkBack announces "button" but a double tap
/// does nothing. Flutter's own tap-target guidelines skip such nodes, so
/// this one checks that every enabled button or link has a tap action.
class ButtonsHaveTapActionGuideline extends AccessibilityGuideline {
  const ButtonsHaveTapActionGuideline();

  @override
  String get description => 'Buttons and links expose a tap action';

  @override
  Evaluation evaluate(WidgetTester tester) {
    var result = const Evaluation.pass();
    for (final view in tester.binding.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root != null) result += _check(root);
    }
    return result;
  }

  Evaluation _check(SemanticsNode node) {
    var result = const Evaluation.pass();
    node.visitChildren((child) {
      result += _check(child);
      return true;
    });
    final data = node.getSemanticsData();
    final flags = data.flagsCollection;
    final actionable = flags.isButton || flags.isLink;
    if (actionable &&
        !node.isMergedIntoParent &&
        !flags.isHidden &&
        flags.isEnabled != ui.Tristate.isFalse &&
        !data.hasAction(ui.SemanticsAction.tap)) {
      result += Evaluation.fail(
        '"${data.label}" is a button or link without a tap action\n',
      );
    }
    return result;
  }
}
